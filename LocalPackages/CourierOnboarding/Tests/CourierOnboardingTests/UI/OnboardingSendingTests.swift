import AppNavigation
import CourierDomain
import CourierUI
import Testing

/// What happens between Send plan and the answer of the server.
@MainActor
@Suite("Sending a plan")
struct OnboardingSendingTests {
    private let hours = OnboardingStepID("hours")

    @Test("The summary stays while the plan is sent, and a second press sends nothing")
    func waitsOnTheSummary() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        let summary = try context.screen(of: "plan")
        let events = context.router.events

        // When
        summary.actions.finish(nil)
        summary.actions.finish(nil)
        await context.sender.waitForRequests(1)
        await drainPendingWork()

        // Then
        #expect(summary.status.value == .sending)
        #expect(context.router.events == events)
        #expect(context.finished.plans.isEmpty)
        #expect(await context.sender.requests.count == 1)
    }

    @Test("A plan that did not arrive leaves the summary as it was, and Try again repeats the same plan")
    func repeatsAFailedPlan() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        let summary = try context.screen(of: "plan")
        let events = context.router.events

        // When
        try await context.send(answeredWith: .failed)

        // Then
        #expect(summary.status.value == .notSent)
        #expect(context.router.events == events)

        // When
        try await context.send(answeredWith: .accepted)

        // Then
        let plans = await context.sender.requests
        #expect(plans.count == 2)
        #expect(plans.first == plans.last)
        #expect(context.finished.plans.count == 1)
    }

    @Test("A plan with a changed answer is a new one")
    func namesAChangedPlanAnew() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try await context.send(answeredWith: .failed)

        // When
        context.router.simulateSystemBack()
        try context.screen(of: "hours").actions.finish(.decimal(30))
        try await context.send(answeredWith: .failed)

        // Then
        let plans = await context.sender.requests
        #expect(plans.map { $0.answers[hours] } == [.decimal(20), .decimal(30)])
        #expect(Set(plans.map(\.id)).count == 2)
    }

    @Test("The next week is a new plan, even with the same answers")
    func namesTheNextPlanAnew() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try await context.send(answeredWith: .accepted)

        // When
        try #require(context.screens.completions.first).planAgain()
        try context.answerUpToTheSummary()
        try await context.send(answeredWith: .accepted)

        // Then
        let plans = await context.sender.requests
        #expect(plans.count == 2)
        #expect(plans.first?.answers == plans.last?.answers)
        #expect(plans.first?.id != plans.last?.id)
    }

    @Test("A rejected answer opens its step with a message and keeps every answer")
    func opensTheRejectedStep() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        let transport = try context.screen(of: "transport")

        // When
        try await context.send(answeredWith: .rejected(step: OnboardingStepID("transport")))

        // Then
        #expect(context.router.events.last == .pop(to: 1))
        #expect(transport.status.value == .rejected)

        // When
        transport.actions.finish(.option(OptionID("scooter")))

        // Then
        #expect(transport.status.value == .normal)
        #expect(context.screens.built.last?.step == "area")
        #expect(context.screens.built.last?.progress.currentAnswer == .option(OptionID("city")))
    }

    @Test("A rejection of a step that is not on the path can only be tried again")
    func survivesAnUnknownRejection() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        let events = context.router.events

        // When
        try await context.send(answeredWith: .rejected(step: OnboardingStepID("equipment-car")))

        // Then
        #expect(context.router.events == events)
        #expect(try context.screen(of: "plan").status.value == .notSent)
    }

    @Test("A new flow opens at the first question without a fitting answer, with the earlier steps under it")
    func goesOnInANewFlow() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()

        // When
        try await context.send(answeredWith: .flowOutOfDate)
        try await context.completeLoading(of: makeCourierFlow(revision: "new", minimumHours: 25), request: 2)

        // Then
        let screen = try #require(context.screens.built.last)
        #expect(screen.step == "hours")
        #expect(screen.status.value == .flowChanged)
        #expect(screen.progress.flow.revision == "new")
        #expect(screen.progress.currentAnswer == nil)
        #expect(context.router.events.last == .setStack(5))
        #expect(context.router.stack.last === screen.screen)

        // When
        context.router.simulateSystemBack()

        // Then
        try context.screen(of: "equipment-bicycle").actions.finish(.options([OptionID("helmet")]))
        #expect(context.screens.built.last?.step == "hours")
    }

    @Test("A new flow that every answer fits opens at its summary")
    func returnsToTheSummaryOfANewFlow() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()

        // When
        try await context.send(answeredWith: .flowOutOfDate)
        try await context.completeLoading(of: makeCourierFlow(revision: "new"), request: 2)

        // Then
        #expect(context.screens.built.last?.step == "plan")
        #expect(context.screens.built.last?.status.value == .flowChanged)

        // When
        try await context.send(answeredWith: .accepted)

        // Then
        #expect(await context.sender.requests.map(\.flow.revision) == ["test", "new"])
        #expect(context.finished.plans.map(\.flow.revision) == ["new"])
    }

    @Test("Going back while the plan is sent cancels it, and the late answer changes nothing", arguments: [
        PlanResult.accepted, .failed, .flowOutOfDate, .rejected(step: OnboardingStepID("transport"))
    ])
    func ignoresALateAnswer(_ result: PlanResult) async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try context.finish("plan")
        await context.sender.waitForRequests(1)

        // When
        context.router.simulateSystemBack()
        let events = context.router.events
        await context.sender.respondToOldestRequest(with: result)
        await drainPendingWork()

        // Then
        #expect(context.router.events == events)
        #expect(context.finished.plans.isEmpty)
        #expect(context.screens.built.allSatisfy { $0.status.value != .rejected })

        // When
        try context.screen(of: "hours").actions.finish(.decimal(20))

        // Then
        #expect(context.screens.built.last?.step == "plan")
        #expect(context.screens.built.last?.status.value == .normal)
    }

    @Test("A stopped coordinator ignores the answer to a plan it was sending")
    func stopCancelsTheSending() async throws {
        // Given
        let context = try Context()
        try await context.startAtSummary()
        try context.finish("plan")
        await context.sender.waitForRequests(1)
        let events = context.router.events

        // When
        context.coordinator.stop()
        await context.sender.respondToOldestRequest(with: .accepted)
        await drainPendingWork()

        // Then
        #expect(context.router.events == events)
        #expect(context.finished.plans.isEmpty)
    }
}
