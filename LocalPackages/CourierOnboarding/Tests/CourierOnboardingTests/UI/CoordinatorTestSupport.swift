import AppNavigation
@testable import CourierDomain
import CourierUI
import Testing

// MARK: - Test context

@MainActor
final class Context {
    let router = FakeRouter()
    let provider = GatedDefinitionProvider()
    let screens = ScreenFactory()
    let finished = FinishRecorder()
    let coordinator: OnboardingCoordinator
    let definition: OnboardingDefinition
    let config: OnboardingConfig

    init(definition: OnboardingDefinition? = nil) throws {
        let definition = try definition ?? makeDefinition()
        self.definition = definition
        config = definition.config
        coordinator = OnboardingCoordinator(
            router: router,
            loadOnboarding: LoadOnboardingUseCase(provider: provider),
            makeLoadingScreen: { [screens] in screens.makeLoadingScreen() },
            makeScreen: { [screens] step, session, config, onFinish, onNavigate in
                screens.makeScreen(
                    step: step,
                    session: session,
                    config: config,
                    onFinish: onFinish,
                    onNavigate: onNavigate
                )
            },
            makeCompletionScreen: { [screens] session, config, onPlanAgain in
                screens.makeCompletionScreen(session: session, config: config, onPlanAgain: onPlanAgain)
            },
            onFinish: { [finished] session in finished.sessions.append(session) }
        )
    }

    /// Hands the pending load its definition and waits for the resulting root install.
    func completeLoading() async throws {
        await provider.waitForRequests(1)
        await provider.respondToOldestRequest(with: definition)
        await router.waitForEvents(2)
    }

    /// Drives the flow to the equipment step so that two screens sit above the root.
    func startAtEquipment() async throws {
        coordinator.start()
        try await completeLoading()
        try #require(screens.built.count == 1)
        screens.built[0].finish(.acknowledged)
        try #require(screens.built.count == 2)
        screens.built[1].finish(.transportMode(.bicycle))
        try #require(screens.built.count == 3)
    }

    /// Answers every step up to and including the summary, which is then the screen on top.
    func startAtSummary() async throws {
        try await startAtEquipment()
        screens.built[2].finish(.equipmentReadiness(try readiness(for: .bicycle)))
        try #require(screens.built.count == 4)
        screens.built[3].finish(.serviceArea(.mixed))
        try #require(screens.built.count == 5)
        let hours = try #require(WeeklyHours(value: 20, bounds: config.weeklyHoursBounds))
        screens.built[4].finish(.weeklyHours(hours))
        try #require(screens.built.last?.step.id == OnboardingStepID("summary"))
    }

    func readiness(for transportMode: TransportMode) throws -> EquipmentReadiness {
        try #require(EquipmentReadiness(
            transportMode: transportMode,
            confirmedItems: Set(config.equipment.items(for: transportMode)),
            configuration: config.equipment
        ))
    }
}

// MARK: - Fakes

@MainActor
final class FakeRouter: NavigationRouter {
    enum Event: Equatable {
        case setRoot
        case push
        case pop
        case popToRoot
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
    func pop() {
        guard stack.count > 1 else { return }
        stack.removeLast()
        record(.pop)
        onTopScreenChanged?(stack.count - 1)
    }

    func popToRoot() {
        guard stack.count > 1 else { return }
        stack.removeSubrange(1...)
        record(.popToRoot)
        onTopScreenChanged?(0)
    }

    func simulateSystemBack() {
        pop()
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

    private func record(_ event: Event) {
        events.append(event)
        let ready = waiters.filter { $0.threshold <= events.count }
        waiters.removeAll { $0.threshold <= events.count }
        ready.forEach { $0.continuation.resume() }
    }
}

/// A provider that only answers when the test says so, which is what makes load ordering observable.
actor GatedDefinitionProvider: OnboardingDefinitionProviding {
    private var pending: [CheckedContinuation<OnboardingDefinition, Never>] = []
    private var receivedRequests = 0
    private var arrivalWaiters: [CheckedContinuation<Void, Never>] = []

    func definition() async -> OnboardingDefinition {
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

    func respondToOldestRequest(with definition: OnboardingDefinition) {
        guard !pending.isEmpty else { return }
        pending.removeFirst().resume(returning: definition)
    }
}

@MainActor
final class ScreenFactory {
    struct Built {
        let step: OnboardingStep
        let session: OnboardingSession
        let screen: NavigationScreen
        let finish: (StepOutput) -> Void
        let navigate: (OnboardingNavigationRequest) -> Void
    }

    struct Completion {
        let session: OnboardingSession
        let screen: NavigationScreen
        let planAgain: () -> Void
    }

    private(set) var built: [Built] = []
    private(set) var completions: [Completion] = []

    func makeLoadingScreen() -> NavigationScreen {
        makeHostScreen()
    }

    func makeScreen(
        step: OnboardingStep,
        session: OnboardingSession,
        config: OnboardingConfig,
        onFinish: @escaping (StepOutput) -> Void,
        onNavigate: @escaping (OnboardingNavigationRequest) -> Void
    ) -> NavigationScreen {
        let screen = makeHostScreen()
        built.append(Built(step: step, session: session, screen: screen, finish: onFinish, navigate: onNavigate))
        return screen
    }

    func makeCompletionScreen(
        session: OnboardingSession,
        config: OnboardingConfig,
        onPlanAgain: @escaping () -> Void
    ) -> NavigationScreen {
        let screen = makeHostScreen()
        completions.append(Completion(session: session, screen: screen, planAgain: onPlanAgain))
        return screen
    }
}

/// Records every session the coordinator hands to its owner when onboarding completes.
@MainActor
final class FinishRecorder {
    var sessions: [OnboardingSession] = []
}

// MARK: - Fixtures

func makeDefinition(prefix: String = "") throws -> OnboardingDefinition {
    let steps = [
        OnboardingStep(id: OnboardingStepID(prefix + "welcome"), kind: .welcome),
        OnboardingStep(id: OnboardingStepID(prefix + "transport"), kind: .transportMode(options: TransportMode.allCases)),
        OnboardingStep(id: OnboardingStepID(prefix + "equipment"), kind: .equipmentReadiness),
        OnboardingStep(id: OnboardingStepID(prefix + "area"), kind: .serviceArea(options: ServiceArea.allCases)),
        OnboardingStep(id: OnboardingStepID(prefix + "hours"), kind: .weeklyHours),
        OnboardingStep(id: OnboardingStepID(prefix + "summary"), kind: .capacitySummary)
    ]
    return OnboardingDefinition(flow: try OnboardingFlowValidator().validate(steps), config: try makeConfig())
}

/// Built without the validator, because no valid flow of the current contract can hold a conditional step.
func makeDefinitionAskingOnlyCarsForAnArea() throws -> OnboardingDefinition {
    let steps = [
        OnboardingStep(id: OnboardingStepID("welcome"), kind: .welcome),
        OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
        OnboardingStep(
            id: OnboardingStepID("area"),
            kind: .serviceArea(options: ServiceArea.allCases),
            condition: StepCondition(transportModes: [.car])
        ),
        OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours),
        OnboardingStep(id: OnboardingStepID("summary"), kind: .capacitySummary)
    ]
    return OnboardingDefinition(flow: ValidatedFlow(steps: steps), config: try makeConfig())
}

func makeConfig() throws -> OnboardingConfig {
    OnboardingConfig(
        weeklyHoursBounds: .standard,
        equipment: try #require(EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .phoneMount],
            .scooter: [.insulatedDeliveryBag, .protectiveHelmet],
            .car: [.insulatedDeliveryBag, .vehicleDocuments]
        ])),
        capacity: try #require(CapacityConfiguration(
            baseStopsPerHour: 2,
            transportMultipliers: [.bicycle: 1, .scooter: 1, .car: 1],
            areaMultipliers: [.cityCenter: 1, .residential: 1, .mixed: 1]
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
