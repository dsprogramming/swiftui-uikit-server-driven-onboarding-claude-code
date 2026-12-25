import AppComposition
import CourierData
import CourierDomain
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
