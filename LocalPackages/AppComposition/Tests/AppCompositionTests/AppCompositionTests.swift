import AppComposition
import CourierData
import CourierDomain
import Foundation
import Testing

@Suite("Application composition")
struct AppCompositionTests {
    @Test("The real bundled graph loads the built-in flow")
    func loadsTheFlow() async {
        #expect(await revision(environment: [:]) == "built-in-1")
    }

    @Test("A debug build lets automation replace the flow through the environment")
    func honorsAnEnvironmentOverrideInDebug() async {
        let revision = await revision(environment: [EnvironmentFlowLoader.environmentKey: Self.shortFlow])

        #if DEBUG
        #expect(revision == "short")
        #else
        #expect(revision == "built-in-1")
        #endif
    }

    @Test("A debug build lets automation answer a plan through the environment")
    func honorsScriptedPlanResults() async throws {
        // Given
        let environment = [EnvironmentPlanSender.environmentKey: EnvironmentPlanSender.environmentValue([.failed])]
        let composition = AppComposition(environment: environment)
        guard case let .ready(flow) = await composition.makeLoadOnboarding()() else {
            Issue.record("The built-in flow did not load")
            return
        }
        // No answers are needed: a script answers without looking at the plan.
        let plan = PlanSubmission(id: UUID(), flow: flow, answers: [:])

        // When
        let result = await composition.makePlanSender().send(plan)

        // Then
        #if DEBUG
        #expect(result == .failed)
        #endif
    }

    private func revision(environment: [String: String]) async -> String? {
        let loaded = await AppComposition(environment: environment).makeLoadOnboarding()()
        guard case let .ready(flow) = loaded else { return nil }
        return flow.revision
    }

    private static let shortFlow = """
    {
      "version": 2,
      "revision": "short",
      "language": "en",
      "steps": [
        { "id": "plan", "type": "summary", "required": true, "title": "Plan", "params": { "completion": { "title": "Ready" } } }
      ]
    }
    """
}
