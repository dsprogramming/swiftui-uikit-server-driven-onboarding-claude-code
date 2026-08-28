import AppNavigation
import CourierDomain
import CourierUI
import Testing

@MainActor
@Suite("Onboarding coordinator")
struct OnboardingCoordinatorTests {
    @Test("A completed load replaces the loading screen with the first step")
    func installsTheFirstStepAfterLoading() async throws {
        // Given
        let context = try Context()

        // When
        context.coordinator.start()

        // Then
        #expect(context.router.events == [.setRoot])
        #expect(context.screens.built.isEmpty)

        // When
        try await context.completeLoading()

        // Then
        #expect(context.router.events == [.setRoot, .setRoot])
        #expect(context.screens.built.map(\.step.id) == [OnboardingStepID("welcome")])
        #expect(context.router.stack.last === context.screens.built.last?.screen)
    }

    @Test("A load that a newer load superseded cannot install its screen")
    func ignoresASupersededLoad() async throws {
        // Given
        let context = try Context()
        let superseded = try makeDefinition(prefix: "stale-")
        let current = try makeDefinition(prefix: "fresh-")

        // When
        context.coordinator.start()
        await context.provider.waitForRequests(1)
        context.coordinator.start()
        await context.provider.waitForRequests(2)
        await context.provider.respondToOldestRequest(with: superseded)
        await context.provider.respondToOldestRequest(with: current)
        await context.router.waitForEvents(3)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .setRoot])
        #expect(context.screens.built.map(\.step.id) == [OnboardingStepID("fresh-welcome")])
    }

    @Test("A screen that already finished cannot advance the flow a second time")
    func ignoresARepeatedCallback() async throws {
        // Given
        let context = try Context()
        context.coordinator.start()
        try await context.completeLoading()
        let welcome = try #require(context.screens.built.first)

        // When
        welcome.finish(.acknowledged)
        welcome.finish(.acknowledged)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .push])
        #expect(context.screens.built.map(\.step.id) == [OnboardingStepID("welcome"), OnboardingStepID("transport")])
    }

    @Test("A screen left behind by Back navigation cannot advance the flow")
    func ignoresACallbackFromAnAbandonedScreen() async throws {
        // Given
        let context = try Context()
        try await context.startAtEquipment()
        let equipment = try #require(context.screens.built.last)
        let readiness = try context.readiness(for: .bicycle)

        // When
        context.router.simulateSystemBack()
        equipment.finish(.equipmentReadiness(readiness))

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .push, .push, .pop])
        #expect(context.screens.built.count == 3)
    }

    @Test("A reported top-screen index rewinds the domain cursor to the visible screen")
    func rewindsTheCursorToTheVisibleScreen() async throws {
        // Given
        let context = try Context()
        try await context.startAtEquipment()
        let transport = try #require(context.screens.built.dropLast().last)

        // When
        context.router.simulateSystemBack()
        transport.finish(.transportMode(.car))

        // Then
        let rebuilt = try #require(context.screens.built.last)
        #expect(rebuilt.step.id == OnboardingStepID("equipment"))
        #expect(rebuilt.session.transportMode == .car)
        #expect(context.router.events == [.setRoot, .setRoot, .push, .push, .pop, .push])
    }

    @Test("A screen asking for the previous step pops and rewinds the cursor with it")
    func popsToThePreviousStepOnRequest() async throws {
        // Given
        let context = try Context()
        try await context.startAtEquipment()
        let equipment = try #require(context.screens.built.last)

        // When
        equipment.navigate(.previousStep)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .push, .push, .pop])

        // When
        let transport = try #require(context.screens.built.dropLast().last)
        transport.finish(.transportMode(.car))

        // Then
        let rebuilt = try #require(context.screens.built.last)
        #expect(rebuilt.step.id == OnboardingStepID("equipment"))
        #expect(rebuilt.session.transportMode == .car)
    }

    @Test("A screen asking for the first step returns to the root in one move")
    func popsToTheRootOnRequest() async throws {
        // Given
        let context = try Context()
        try await context.startAtEquipment()
        let equipment = try #require(context.screens.built.last)

        // When
        equipment.navigate(.firstStep)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .push, .push, .popToRoot])
        #expect(context.router.stack.count == 1)

        // When
        let welcome = try #require(context.screens.built.first)
        welcome.finish(.acknowledged)

        // Then
        #expect(context.screens.built.last?.step.id == OnboardingStepID("transport"))
    }

    @Test("A screen left behind by Back navigation cannot request navigation either")
    func ignoresANavigationRequestFromAnAbandonedScreen() async throws {
        // Given
        let context = try Context()
        try await context.startAtEquipment()
        let equipment = try #require(context.screens.built.last)

        // When
        context.router.simulateSystemBack()
        equipment.navigate(.previousStep)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .push, .push, .pop])
    }

    @Test("The first step has nothing to go back to")
    func ignoresANavigationRequestFromTheRoot() async throws {
        // Given
        let context = try Context()
        context.coordinator.start()
        try await context.completeLoading()
        let welcome = try #require(context.screens.built.first)

        // When
        welcome.navigate(.previousStep)
        welcome.navigate(.firstStep)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot])
    }

    @Test("Stopping the coordinator keeps an in-flight load from installing a screen")
    func stopCancelsAnInFlightLoad() async throws {
        // Given
        let context = try Context()
        context.coordinator.start()
        await context.provider.waitForRequests(1)

        // When
        context.coordinator.stop()
        await context.provider.respondToOldestRequest(with: context.definition)
        await drainPendingWork()

        // Then
        #expect(context.router.events == [.setRoot])
        #expect(context.screens.built.isEmpty)
    }
}

// MARK: - Test context

@MainActor
private final class Context {
    let router = FakeRouter()
    let provider = GatedDefinitionProvider()
    let screens = ScreenFactory()
    let coordinator: OnboardingCoordinator
    let definition: OnboardingDefinition
    let config: OnboardingConfig

    init() throws {
        let definition = try makeDefinition()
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
            onFinish: { _ in }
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
private final class FakeRouter: NavigationRouter {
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
private actor GatedDefinitionProvider: OnboardingDefinitionProviding {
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
private final class ScreenFactory {
    struct Built {
        let step: OnboardingStep
        let session: OnboardingSession
        let screen: NavigationScreen
        let finish: (StepOutput) -> Void
        let navigate: (OnboardingNavigationRequest) -> Void
    }

    private(set) var built: [Built] = []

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
}

// MARK: - Fixtures

private func makeDefinition(prefix: String = "") throws -> OnboardingDefinition {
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

private func makeConfig() throws -> OnboardingConfig {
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
private func drainPendingWork() async {
    for _ in 0..<10 { await Task.yield() }
}

#if canImport(UIKit)
import UIKit

private func makeHostScreen() -> NavigationScreen { UIViewController() }
#else
private final class HostScreen {}

private func makeHostScreen() -> NavigationScreen { HostScreen() }
#endif
