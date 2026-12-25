import AppNavigation
import CourierDomain
import CourierUI
import Testing

/// What happens once the plan is accepted: the completion screen, and starting another plan from it.
@MainActor
@Suite("Onboarding completion")
struct OnboardingCompletionTests {
    @Test("An accepted plan replaces the whole stack with the completion screen and reports the plan once")
    func presentsCompletionAfterTheSummary() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        let summary = try #require(context.screens.built.last)

        // When
        try await context.send(answeredWith: .accepted)

        // Then
        let completion = try #require(context.screens.completions.first)
        #expect(context.router.events.suffix(1) == [.setRoot])
        #expect(context.router.stack.count == 1)
        #expect(context.router.stack.last === completion.screen)
        #expect(completion.progress == summary.progress)
        #expect(context.finished.plans == [summary.progress])
    }

    @Test("Once the completion screen shows, the summary it replaced can neither finish nor navigate")
    func ignoresTheReplacedSummary() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        let summary = try #require(context.screens.built.last)
        try await context.send(answeredWith: .accepted)
        let eventsAtCompletion = context.router.events

        // When
        summary.actions.finish(nil)
        summary.actions.navigate(.firstStep)
        summary.actions.navigate(.step(OnboardingStepID("transport")))

        // Then
        #expect(context.router.events == eventsAtCompletion)
        #expect(context.screens.completions.count == 1)
        #expect(context.finished.plans.count == 1)
    }

    @Test("Planning again starts from the first step with every answer discarded")
    func planningAgainStartsAFreshPlan() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try await context.send(answeredWith: .accepted)
        let completion = try #require(context.screens.completions.first)
        let screensBeforeRestart = context.screens.built.count

        // When
        completion.planAgain()

        // Then
        let welcome = try #require(context.screens.built.last)
        #expect(context.screens.built.count == screensBeforeRestart + 1)
        #expect(welcome.step == "welcome")
        #expect(welcome.progress.answers.isEmpty)
        #expect(context.router.events.suffix(2) == [.setRoot, .setRoot])
        #expect(context.router.stack.count == 1)

        // When
        welcome.actions.finish(nil)

        // Then
        let transport = try #require(context.screens.built.last)
        #expect(transport.step == "transport")
        #expect(transport.progress.currentAnswer == nil)
    }

    @Test("A repeated Plan again starts only one new plan")
    func ignoresARepeatedPlanAgain() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try await context.send(answeredWith: .accepted)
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
        try await context.send(answeredWith: .accepted)
        let completion = try #require(context.screens.completions.first)

        // When
        context.router.simulateTopScreenReport(0)
        completion.planAgain()

        // Then
        #expect(context.screens.built.last?.step == "welcome")
        #expect(context.screens.built.last?.progress.answers.isEmpty == true)
    }

    @Test("A stopped coordinator ignores Plan again from the completion screen it left behind")
    func stopDisarmsTheCompletionScreen() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try await context.send(answeredWith: .accepted)
        let completion = try #require(context.screens.completions.first)
        let eventsAtStop = context.router.events

        // When
        context.coordinator.stop()
        completion.planAgain()

        // Then
        #expect(context.router.events == eventsAtStop)
    }
}
