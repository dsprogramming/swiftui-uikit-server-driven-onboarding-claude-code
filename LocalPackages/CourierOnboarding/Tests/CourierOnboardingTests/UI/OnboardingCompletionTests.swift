import AppNavigation
import CourierDomain
import CourierUI
import Testing

/// What happens once the summary is accepted: the completion screen, and starting another plan from it.
@MainActor
@Suite("Onboarding completion")
struct OnboardingCompletionTests {
    @Test("Finishing the summary replaces the whole stack with the completion screen and reports the session once")
    func presentsCompletionAfterTheSummary() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        let summary = try #require(context.screens.built.last)

        // When
        summary.finish(.acknowledged)

        // Then
        let completion = try #require(context.screens.completions.first)
        #expect(context.router.events.suffix(1) == [.setRoot])
        #expect(context.router.stack.count == 1)
        #expect(context.router.stack.last === completion.screen)
        #expect(completion.session == summary.session)
        #expect(context.finished.sessions == [summary.session])
    }

    @Test("Once the completion screen shows, the summary it replaced can neither finish nor navigate")
    func ignoresTheReplacedSummary() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        let summary = try #require(context.screens.built.last)
        summary.finish(.acknowledged)
        let eventsAtCompletion = context.router.events

        // When
        summary.finish(.acknowledged)
        summary.navigate(.firstStep)
        summary.navigate(.previousStep)

        // Then
        #expect(context.router.events == eventsAtCompletion)
        #expect(context.screens.completions.count == 1)
        #expect(context.finished.sessions.count == 1)
    }

    @Test("Planning again starts from the first step with every answer discarded")
    func planningAgainStartsAFreshPlan() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try #require(context.screens.built.last).finish(.acknowledged)
        let completion = try #require(context.screens.completions.first)
        let screensBeforeRestart = context.screens.built.count

        // When
        completion.planAgain()

        // Then
        let welcome = try #require(context.screens.built.last)
        #expect(context.screens.built.count == screensBeforeRestart + 1)
        #expect(welcome.step.id == OnboardingStepID("welcome"))
        #expect(welcome.session == OnboardingSession())
        #expect(context.router.events.suffix(2) == [.setRoot, .setRoot])
        #expect(context.router.stack.count == 1)

        // When
        welcome.finish(.acknowledged)

        // Then
        let transport = try #require(context.screens.built.last)
        #expect(transport.step.id == OnboardingStepID("transport"))
        #expect(transport.session.transportMode == nil)
    }

    @Test("A repeated Plan again starts only one new plan")
    func ignoresARepeatedPlanAgain() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try #require(context.screens.built.last).finish(.acknowledged)
        let completion = try #require(context.screens.completions.first)
        let screensBeforeRestart = context.screens.built.count
        let eventsBeforeRestart = context.router.events.count

        // When
        completion.planAgain()
        completion.planAgain()

        // Then
        #expect(context.screens.built.count == screensBeforeRestart + 1)
        #expect(context.router.events.count == eventsBeforeRestart + 1)
    }

    @Test("The root index the router reports for the completion screen does not rewind the finished flow")
    func ignoresTheCompletionRootReport() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try #require(context.screens.built.last).finish(.acknowledged)
        let completion = try #require(context.screens.completions.first)

        // When
        context.router.simulateTopScreenReport(0)
        completion.planAgain()

        // Then
        #expect(context.screens.built.last?.step.id == OnboardingStepID("welcome"))
        #expect(context.screens.built.last?.session == OnboardingSession())
    }

    @Test("A stopped coordinator ignores Plan again from the completion screen it left behind")
    func stopDisarmsTheCompletionScreen() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try #require(context.screens.built.last).finish(.acknowledged)
        let completion = try #require(context.screens.completions.first)
        let eventsAtStop = context.router.events

        // When
        context.coordinator.stop()
        completion.planAgain()

        // Then
        #expect(context.router.events == eventsAtStop)
    }
}
