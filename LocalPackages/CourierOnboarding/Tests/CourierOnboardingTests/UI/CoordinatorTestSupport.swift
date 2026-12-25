import AppNavigation
import CourierDomain
import CourierUI
import Testing

// MARK: - Test context

@MainActor
final class Context {
    let router = FakeRouter()
    let provider = GatedFlowProvider()
    let screens = ScreenRecorder()
    let finished = FinishRecorder()
    let coordinator: OnboardingCoordinator
    let flow: FlowDefinition

    init() throws {
        flow = try makeCourierFlow()
        coordinator = OnboardingCoordinator(
            router: router,
            loadOnboarding: LoadOnboardingUseCase(provider: provider),
            screens: screens,
            onFinish: { [finished] progress in finished.plans.append(progress) }
        )
    }

    /// Hands the pending load its flow and waits for the resulting root install.
    func completeLoading() async throws {
        await provider.waitForRequests(1)
        await provider.respondToOldestRequest(with: .ready(flow))
        await router.waitForEvents(2)
    }

    /// Goes to the equipment of a bicycle, with three screens below it.
    func startAtEquipment() async throws {
        coordinator.start()
        try await completeLoading()
        try finish("welcome")
        try finish("transport", with: .option(OptionID("bicycle")))
        try finish("area", with: .option(OptionID("city")))
        try #require(screens.built.last?.step == "equipment-bicycle")
    }

    /// Answers every step before the summary, which is then the screen on top.
    func startAtSummary() async throws {
        try await startAtEquipment()
        try finish("equipment-bicycle", with: .options([OptionID("helmet")]))
        try finish("hours", with: .decimal(20))
        try #require(screens.built.last?.step == "plan")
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
        case push
        case pop(to: Int)
        case systemBack
    }

    var onTopScreenChanged: ((Int) -> Void)?

    private(set) var stack: [NavigationScreen] = []
    private(set) var events: [Event] = []
    private var waiters: [(threshold: Int, continuation: CheckedContinuation<Void, Never>)] = []

    func setRoot(_ screen: NavigationScreen) {
        stack = [screen]
        record(.setRoot)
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

/// A provider that only answers when the test says so, which is what makes load ordering observable.
actor GatedFlowProvider: FlowProviding {
    private var pending: [CheckedContinuation<LoadedFlow, Never>] = []
    private var receivedRequests = 0
    private var arrivalWaiters: [CheckedContinuation<Void, Never>] = []

    func flow() async -> LoadedFlow {
        await withCheckedContinuation { continuation in
            pending.append(continuation)
            receivedRequests += 1
            arrivalWaiters.forEach { $0.resume() }
            arrivalWaiters.removeAll()
        }
    }

    func waitForRequests(_ count: Int) async {
        while receivedRequests < count {
            await withCheckedContinuation { arrivalWaiters.append($0) }
        }
    }

    func respondToOldestRequest(with flow: LoadedFlow) {
        guard !pending.isEmpty else { return }
        pending.removeFirst().resume(returning: flow)
    }
}

@MainActor
final class ScreenRecorder: OnboardingScreenBuilding {
    struct Built {
        let progress: FlowProgress
        let screen: NavigationScreen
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

    func makeStepScreen(_ progress: FlowProgress, actions: StepActions) -> NavigationScreen {
        let screen = makeHostScreen()
        built.append(Built(progress: progress, screen: screen, actions: actions))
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
func makeCourierFlow(revision: String = "test") throws -> FlowDefinition {
    try makeFlow([
        makeInfo("welcome"),
        makeChoice("transport", of: ["bicycle", "scooter", "car"]),
        makeChoice("area", of: ["city", "suburb"]),
        makeEquipment("equipment-bicycle", item: "helmet", for: "bicycle"),
        makeEquipment("equipment-car", item: "documents", for: "car"),
        FlowStep(id: OnboardingStepID("hours"), title: "Hours", content: .input(makeInput())),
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
