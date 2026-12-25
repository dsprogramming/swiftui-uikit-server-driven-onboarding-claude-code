import AppNavigation
import CourierDomain
import CourierUI
import Testing

@MainActor
@Suite("Onboarding coordinator")
struct OnboardingCoordinatorTests {
    private let transport = OnboardingStepID("transport")
    private let bicycle = StepAnswer.option(OptionID("bicycle"))
    private let scooter = StepAnswer.option(OptionID("scooter"))
    private let car = StepAnswer.option(OptionID("car"))
    private let city = StepAnswer.option(OptionID("city"))

    // MARK: - Loading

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
        #expect(context.screens.built.map(\.step) == ["welcome"])
        #expect(context.router.stack.last === context.screens.built.last?.screen)
    }

    @Test("A load that a newer load superseded cannot install its screen")
    func ignoresASupersededLoad() async throws {
        // Given
        let context = try Context()

        // When
        context.coordinator.start()
        await context.provider.waitForRequests(1)
        context.coordinator.start()
        await context.provider.waitForRequests(2)
        await context.provider.respondToOldestRequest(with: .ready(try makeCourierFlow(revision: "stale")))
        await context.provider.respondToOldestRequest(with: .ready(try makeCourierFlow(revision: "fresh")))
        await context.router.waitForEvents(3)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .setRoot])
        #expect(context.screens.built.map(\.progress.flow.revision) == ["fresh"])
    }

    @Test("Stopping the coordinator keeps an in-flight load from installing a screen")
    func stopCancelsAnInFlightLoad() async throws {
        // Given
        let context = try Context()
        context.coordinator.start()
        await context.provider.waitForRequests(1)

        // When
        context.coordinator.stop()
        await context.provider.respondToOldestRequest(with: .ready(context.flow))
        await drainPendingWork()

        // Then
        #expect(context.router.events == [.setRoot])
        #expect(context.screens.built.isEmpty)
    }

    @Test("A flow that needs a newer app shows the request to update, and Try again loads once more")
    func asksForAnUpdate() async throws {
        // Given
        let context = try Context()
        context.coordinator.start()
        await context.provider.waitForRequests(1)

        // When
        await context.provider.respondToOldestRequest(with: .updateRequired)
        await context.router.waitForEvents(2)

        // Then
        #expect(context.screens.built.isEmpty)
        let tryAgain = try #require(context.screens.updates.first)

        // When
        tryAgain()
        tryAgain()
        await context.provider.waitForRequests(2)
        await context.provider.respondToOldestRequest(with: .ready(context.flow))
        await context.router.waitForEvents(4)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .setRoot, .setRoot])
        #expect(context.screens.built.map(\.step) == ["welcome"])
    }

    // MARK: - Going on

    @Test("A screen that already finished cannot advance the flow a second time")
    func ignoresARepeatedCallback() async throws {
        // Given
        let context = try Context()
        context.coordinator.start()
        try await context.completeLoading()
        let welcome = try context.screen(of: "welcome")

        // When
        welcome.actions.finish(nil)
        welcome.actions.finish(nil)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot, .push])
        #expect(context.screens.built.map(\.step) == ["welcome", "transport"])
    }

    @Test("A screen left behind by Back can neither advance the flow nor navigate")
    func ignoresAnAbandonedScreen() async throws {
        // Given
        let context = try Context()
        try await context.startAtEquipment()
        let equipment = try context.screen(of: "equipment-bicycle")
        context.router.simulateSystemBack()
        let events = context.router.events

        // When
        equipment.actions.finish(.options([OptionID("helmet")]))
        equipment.actions.navigate(.step(transport))
        equipment.actions.navigate(.firstStep)

        // Then
        #expect(context.router.events == events)
        #expect(context.screens.built.count == 4)
    }

    // MARK: - Going back

    @Test("Back after a skipped step returns to the screen before it, and Continue goes on from there")
    func goesBackAndOnPastASkippedStep() async throws {
        // Given
        let context = try Context()
        context.coordinator.start()
        try await context.completeLoading()
        try context.finish("welcome")
        try context.finish("transport", with: scooter)
        try context.finish("area", with: city)
        try context.finish("hours", with: .decimal(20))
        #expect(context.screens.built.last?.step == "plan")

        // When
        context.router.simulateSystemBack()
        try context.screen(of: "hours").actions.finish(.decimal(30))

        // Then
        #expect(context.screens.built.last?.step == "plan")
        #expect(context.screens.built.last?.progress.answers[OnboardingStepID("hours")] == .decimal(30))
        #expect(context.router.stack.count == 5)
    }

    @Test("Changing an earlier choice returns past the screens between, and the new choice opens its own step")
    func returnsToTheChoiceAStepDependsOn() async throws {
        // Given
        let context = try Context()
        try await context.startAtEquipment()

        // When
        try context.screen(of: "equipment-bicycle").actions.navigate(.step(transport))

        // Then
        #expect(context.router.events.last == .pop(to: 1))
        #expect(context.router.stack.count == 2)

        // When
        try context.screen(of: "transport").actions.finish(car)
        try context.finish("area", with: city)

        // Then
        #expect(context.screens.built.last?.step == "equipment-car")
        #expect(context.screens.built.last?.progress.currentAnswer == nil)
    }

    @Test("The equipment confirmed for a transport is there again after changing to another one and back")
    func keepsTheEquipmentOfEveryTransport() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try context.screen(of: "plan").actions.navigate(.firstStep)

        // When
        try context.screen(of: "welcome").actions.finish(nil)
        try context.finish("transport", with: car)
        context.router.simulateSystemBack()
        try context.screen(of: "transport").actions.finish(bicycle)
        try context.finish("area", with: city)

        // Then
        #expect(context.screens.built.last?.step == "equipment-bicycle")
        #expect(context.screens.built.last?.progress.currentAnswer == .options([OptionID("helmet")]))
    }

    @Test("A screen asking for the first step returns to the root in one move and keeps every answer")
    func popsToTheRootOnRequest() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()

        // When
        try context.screen(of: "plan").actions.navigate(.firstStep)

        // Then
        #expect(context.router.events.last == .pop(to: 0))
        #expect(context.router.stack.count == 1)

        // When
        try context.screen(of: "welcome").actions.finish(nil)

        // Then
        #expect(context.screens.built.last?.step == "transport")
        #expect(context.screens.built.last?.progress.currentAnswer == bicycle)
    }

    @Test("The first step has nothing to go back to")
    func ignoresANavigationRequestFromTheRoot() async throws {
        // Given
        let context = try Context()
        context.coordinator.start()
        try await context.completeLoading()
        let welcome = try context.screen(of: "welcome")

        // When
        welcome.actions.navigate(.step(transport))
        welcome.actions.navigate(.firstStep)

        // Then
        #expect(context.router.events == [.setRoot, .setRoot])
    }
}
