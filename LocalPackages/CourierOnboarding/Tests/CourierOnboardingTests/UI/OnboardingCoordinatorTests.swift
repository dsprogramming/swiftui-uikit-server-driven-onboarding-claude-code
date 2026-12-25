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

    @Test("A reported top-screen index rewinds the flow to the visible screen")
    func rewindsTheFlowToTheVisibleScreen() async throws {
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

    @Test("Back after a skipped step returns to the screen before it, and Continue goes on from there")
    func goesBackAndOnPastASkippedStep() async throws {
        // Given
        let context = try Context(definition: makeDefinitionAskingOnlyCarsForAnArea())
        context.coordinator.start()
        try await context.completeLoading()
        context.screens.built[0].finish(.acknowledged)
        try #require(context.screens.built.count == 2)
        context.screens.built[1].finish(.transportMode(.bicycle))
        let hours = try #require(context.screens.built.last)
        try #require(hours.step.id == OnboardingStepID("hours"))
        hours.finish(.acknowledged)
        try #require(context.screens.built.last?.step.id == OnboardingStepID("summary"))

        // When
        context.router.simulateSystemBack()
        hours.finish(.acknowledged)

        // Then
        #expect(context.screens.built.last?.step.id == OnboardingStepID("summary"))
        #expect(context.router.events == [.setRoot, .setRoot, .push, .push, .push, .pop, .push])
        #expect(context.router.stack.count == 4)
    }

    @Test("A screen asking for the previous step pops and rewinds the flow with it")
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
