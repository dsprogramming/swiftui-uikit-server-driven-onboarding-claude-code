@testable import CourierData
import CourierDomain
import Foundation
import Testing

@Suite("Flow repository")
struct FlowRepositoryTests {
    @Test("The flow that ships with the app is complete")
    func loadsTheBundledFlow() async throws {
        let flow = try await readyFlow(from: BundledFlowLoader())

        #expect(flow == BuiltInFlow.value)
        #expect(flow.skipped.isEmpty)
        #expect(flow.steps.map(\.id.rawValue) == [
            "welcome", "transport", "equipment-bicycle", "equipment-scooter", "equipment-car", "area", "availability", "plan"
        ])
    }

    @Test("A flow the app cannot read is replaced by the built-in one", arguments: [
        "not json",
        #"{ "version": 1, "steps": [{ "id": "welcome", "type": "welcome" }] }"#,
        #"{ "version": 2, "revision": "a", "language": "en", "steps": [] }"#
    ])
    func fallsBack(_ text: String) async throws {
        #expect(try await readyFlow(from: StaticFlow(text: text)) == BuiltInFlow.value)
    }

    @Test("A source that fails is replaced by the built-in flow")
    func fallsBackWithoutASource() async throws {
        #expect(try await readyFlow(from: StaticFlow(text: nil)) == BuiltInFlow.value)
    }

    @Test("A required step the app does not know asks for an update instead of falling back")
    func asksForAnUpdate() async {
        let source = StaticFlow(text: Self.flow(askingForAPhoto: "true"))

        #expect(await FlowRepository(source: source).flow() == .updateRequired)
    }

    @Test("An optional step the app does not know is left out, and the rest of the flow is used")
    func skipsAnOptionalStep() async throws {
        let flow = try await readyFlow(from: StaticFlow(text: Self.flow(askingForAPhoto: "false")))

        #expect(flow.revision == "photo")
        #expect(flow.steps.map(\.id.rawValue) == ["plan"])
        #expect(flow.skipped == [SkippedStep(id: OnboardingStepID("photo"), reason: .unsupported)])
    }

    @Test("Automation can replace the flow through the environment, and the rules still apply")
    func readsTheEnvironment() async throws {
        let key = EnvironmentFlowLoader.environmentKey
        let bundled = BundledFlowLoader()

        let replaced = EnvironmentFlowLoader(environment: [key: Self.flow(askingForAPhoto: "false")], fallback: bundled)
        #expect(try await readyFlow(from: replaced).revision == "photo")

        let broken = EnvironmentFlowLoader(environment: [key: "{}"], fallback: bundled)
        #expect(try await readyFlow(from: broken) == BuiltInFlow.value)

        let absent = EnvironmentFlowLoader(environment: [:], fallback: bundled)
        #expect(try await absent.load() == bundled.load())
    }

    private func readyFlow(from source: some FlowLoading) async throws -> FlowDefinition {
        let loaded = await FlowRepository(source: source).flow()
        guard case let .ready(flow) = loaded else {
            throw UnexpectedUpdate()
        }
        return flow
    }

    private static func flow(askingForAPhoto required: String) -> String {
        """
        { "version": 2, "revision": "photo", "language": "en", "steps": [
          { "id": "photo", "type": "camera", "required": \(required), "title": "Take a photo" },
          { "id": "plan", "type": "summary", "required": true, "title": "Plan", "params": { "completion": { "title": "Ready" } } }
        ] }
        """
    }
}

private struct UnexpectedUpdate: Error {}

private struct StaticFlow: FlowLoading {
    let text: String?

    func load() async throws -> Data {
        guard let text else { throw CocoaError(.fileNoSuchFile) }
        return Data(text.utf8)
    }
}
