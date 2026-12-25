import AppNavigation
import CourierDomain
import CourierUI
import Foundation
import Testing

// MARK: - Test context

@MainActor
final class Context {
    let router = FakeRouter()
    let provider = Gate<Void, LoadedFlow>()
    let sender = Gate<PlanSubmission, PlanResult>()
    let screens = ScreenRecorder()
    let finished = FinishRecorder()
    let coordinator: OnboardingCoordinator
    let flow: FlowDefinition

    init() throws {
        flow = try makeCourierFlow()
        coordinator = OnboardingCoordinator(
            router: router,
            loadOnboarding: LoadOnboardingUseCase(provider: GatedFlowProvider(gate: provider)),
            planSender: GatedPlanSender(gate: sender),
            screens: screens,
            onFinish: { [finished] progress in finished.plans.append(progress) }
        )
    }

    /// Hands the pending load its flow and waits for the resulting root install.
    func completeLoading() async throws {
        try await completeLoading(of: flow, request: 1)
    }

    func completeLoading(of flow: FlowDefinition, request: Int) async throws {
        await provider.waitForRequests(request)
        let events = router.events.count
        await provider.respondToOldestRequest(with: .ready(flow))
        await router.waitForEvents(events + 1)
    }

    /// Presses Send plan on the newest screen and waits until its answer is on the screen.
    func send(answeredWith result: PlanResult) async throws {
        let requests = await sender.requests.count
        let summary = try #require(screens.built.last)
        try finish("plan")
        await sender.waitForRequests(requests + 1)
        await sender.respondToOldestRequest(with: result)
        // Every answer either changes the summary or replaces it with another screen.
        while summary.status.value == .sending, router.stack.last === summary.screen { await Task.yield() }
    }

    /// Goes to the equipment of a bicycle, with three screens below it.
    func startAtEquipment() async throws {
        coordinator.start()
        try await completeLoading()
        try answerUpToTheEquipment()
    }

    func answerUpToTheSummary() throws {
        try answerUpToTheEquipment()
        try finish("equipment-bicycle", with: .options([OptionID("helmet")]))
        try finish("hours", with: .decimal(20))
        try #require(screens.built.last?.step == "plan")
    }

    private func answerUpToTheEquipment() throws {
        try finish("welcome")
        try finish("transport", with: .option(OptionID("bicycle")))
        try finish("area", with: .option(OptionID("city")))
        try #require(screens.built.last?.step == "equipment-bicycle")
    }

    /// Answers every step before the summary, which is then the screen on top.
    func startAtSummary() async throws {
        coordinator.start()
        try await completeLoading()
        try answerUpToTheSummary()
    }

    /// Finishes the newest screen, which has to be the one of this step.
    func finish(_ step: String, with answer: StepAnswer? = nil) throws {
        let screen = try #require(screens.built.last)
        try #require(screen.step == step)
        screen.actions.finish(answer)
    }

    /// The newest screen of a step, which can already be under another one or gone.
    func screen(of step: String) throws -> ScreenRecorder.Built {
        try #require(screens.built.last { $0.step == step })
    }
}

// MARK: - Fakes

@MainActor
final class FakeRouter: NavigationRouter {
    enum Event: Equatable {
        case setRoot
        case setStack(Int)
        case push
        case pop(to: Int)
        case systemBack
    }

    var onTopScreenChanged: ((Int) -> Void)?

    private(set) var stack: [NavigationScreen] = []
    private(set) var events: [Event] = []
    private var waiters: [(threshold: Int, continuation: CheckedContinuation<Void, Never>)] = []

    func setStack(_ screens: [NavigationScreen]) {
        stack = screens
        record(screens.count == 1 ? .setRoot : .setStack(screens.count))
    }

    func push(_ screen: NavigationScreen) {
        stack.append(screen)
        record(.push)
    }

    /// Reports the new top index the way `UINavigationController` does, for a requested pop as much as for a system Back.
    func pop(to index: Int) {
        guard stack.dropLast().indices.contains(index) else { return }
        record(.pop(to: index))
        show(index)
    }

    func simulateSystemBack() {
        guard stack.count > 1 else { return }
        record(.systemBack)
        show(stack.count - 2)
    }

    /// Reports a top index without changing the stack, the way the UIKit adapter does after installing a new root.
    func simulateTopScreenReport(_ index: Int) {
        onTopScreenChanged?(index)
    }

    /// Suspends until the router has seen `count` events, so a test never polls for an asynchronous install.
    func waitForEvents(_ count: Int) async {
        guard events.count < count else { return }
        await withCheckedContinuation { waiters.append((count, $0)) }
    }

    private func show(_ index: Int) {
        stack.removeSubrange((index + 1)...)
        onTopScreenChanged?(index)
    }

    private func record(_ event: Event) {
        events.append(event)
        let ready = waiters.filter { $0.threshold <= events.count }
        waiters.removeAll { $0.threshold <= events.count }
        ready.forEach { $0.continuation.resume() }
    }
}

/// Only answers when the test says so, which is what makes the order of asynchronous work observable.
actor Gate<Request: Sendable, Response: Sendable> {
    private(set) var requests: [Request] = []
    private var pending: [CheckedContinuation<Response, Never>] = []
    private var arrivalWaiters: [CheckedContinuation<Void, Never>] = []

    /// Ignores cancellation on purpose, so a test can deliver an answer nobody waits for any more.
    func response(to request: Request) async -> Response {
        await withCheckedContinuation { continuation in
            pending.append(continuation)
            requests.append(request)
            arrivalWaiters.forEach { $0.resume() }
            arrivalWaiters.removeAll()
        }
    }

    func waitForRequests(_ count: Int) async {
        while requests.count < count {
            await withCheckedContinuation { arrivalWaiters.append($0) }
        }
    }

    func respondToOldestRequest(with response: Response) {
        guard !pending.isEmpty else { return }
        pending.removeFirst().resume(returning: response)
    }
}

private struct GatedFlowProvider: FlowProviding {
    let gate: Gate<Void, LoadedFlow>

    func flow() async -> LoadedFlow { await gate.response(to: ()) }
}

private struct GatedPlanSender: PlanSending {
    let gate: Gate<PlanSubmission, PlanResult>

    func send(_ plan: PlanSubmission) async -> PlanResult { await gate.response(to: plan) }
}

@MainActor
final class ScreenRecorder: OnboardingScreenBuilding {
    struct Built {
        let progress: FlowProgress
        let screen: NavigationScreen
        let status: StepStatus
        let actions: StepActions

        var step: String { progress.currentStep.id.rawValue }
    }

    struct Completion {
        let progress: FlowProgress
        let screen: NavigationScreen
        let planAgain: () -> Void
    }

    private(set) var built: [Built] = []
    private(set) var completions: [Completion] = []
    private(set) var updates: [() -> Void] = []

    func makeLoadingScreen() -> NavigationScreen {
        makeHostScreen()
    }

    func makeStepScreen(_ progress: FlowProgress, status: StepStatus, actions: StepActions) -> NavigationScreen {
        let screen = makeHostScreen()
        built.append(Built(progress: progress, screen: screen, status: status, actions: actions))
        return screen
    }

    func makeCompletionScreen(_ progress: FlowProgress, onPlanAgain: @escaping () -> Void) -> NavigationScreen {
        let screen = makeHostScreen()
        completions.append(Completion(progress: progress, screen: screen, planAgain: onPlanAgain))
        return screen
    }

    func makeUpdateScreen(onTryAgain: @escaping () -> Void) -> NavigationScreen {
        updates.append(onTryAgain)
        return makeHostScreen()
    }
}

/// Records every plan the coordinator hands to its owner when onboarding completes.
@MainActor
final class FinishRecorder {
    var plans: [FlowProgress] = []
}

// MARK: - Fixtures

/// A bicycle and a car have their own equipment, and a scooter is not asked about any.
///
/// The area stands between the transport and the equipment, so changing the transport is a move of two screens.
func makeCourierFlow(revision: String = "test", minimumHours: Decimal = 5) throws -> FlowDefinition {
    try makeFlow([
        makeInfo("welcome"),
        makeChoice("transport", of: ["bicycle", "scooter", "car"]),
        makeChoice("area", of: ["city", "suburb"]),
        makeEquipment("equipment-bicycle", item: "helmet", for: "bicycle"),
        makeEquipment("equipment-car", item: "documents", for: "car"),
        FlowStep(id: OnboardingStepID("hours"), title: "Hours", content: .input(makeInput(minimum: minimumHours))),
        makeSummary()
    ], revision: revision)
}

private func makeEquipment(_ id: String, item: String, for transport: String) -> FlowStep {
    FlowStep(
        id: OnboardingStepID(id),
        title: id,
        conditions: [only(transport, of: "transport")],
        content: .multiChoice(MultiChoiceContent(
            label: "Equipment",
            options: [ChoiceOption(id: OptionID(item), title: item)],
            minimumSelected: 1,
            changeButton: "Change transport"
        ))
    )
}

/// Gives an in-flight load task every chance to install a screen, so that a "nothing happened" assertion means something.
func drainPendingWork() async {
    for _ in 0..<10 { await Task.yield() }
}

#if canImport(UIKit)
import UIKit

// Main-actor isolated because UIViewController's initializer is, up to the iOS 18 SDK.
@MainActor
func makeHostScreen() -> NavigationScreen { UIViewController() }
#else
final class HostScreen {}

@MainActor
func makeHostScreen() -> NavigationScreen { HostScreen() }
#endif
