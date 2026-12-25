import CourierDomain
import Foundation

/// The document an app sends with a finished plan, version 1 of the answers.
struct PlanDocumentDTO: Encodable {
    /// A question on the path without an answer, or with an answer of another type, which no screen can produce.
    struct UnusableAnswer: Error {
        let step: OnboardingStepID
    }

    struct Flow: Encodable {
        let version: Int
        let revision: String
        let language: String
    }

    struct Client: Encodable {
        let platform: String
        let appVersion: String
    }

    struct Answer: Encodable {
        let step: String
        let type: String
        let value: Value
    }

    /// Exactly one field is set, and the others are left out of the document.
    struct Value: Encodable {
        var option: String?
        var options: [String]?
        var decimal: String?
    }

    struct Skipped: Encodable {
        let step: String
        let reason: String
    }

    struct Shown: Encodable {
        let estimate: Int?
    }

    let version = 1
    let submissionId: String
    let flow: Flow
    let client: Client
    let answers: [Answer]
    let skipped: [Skipped]
    let shown: Shown

    init(_ plan: PlanSubmission, appVersion: String) throws {
        submissionId = plan.id.uuidString.lowercased()
        flow = Flow(version: FlowDocumentDTO.supportedVersion, revision: plan.flow.revision, language: plan.flow.language)
        client = Client(platform: "ios", appVersion: appVersion)
        answers = try plan.flow.path(for: plan.answers).compactMap { try Answer($0, answer: plan.answers[$0.id]) }
        skipped = plan.flow.skipped.map { Skipped(step: $0.id.rawValue, reason: $0.reason.wireName) }
        shown = Shown(estimate: plan.flow.estimate(for: plan.answers))
    }
}

private extension PlanDocumentDTO.Answer {
    /// Nothing for a step that asks nothing.
    init?(_ step: FlowStep, answer: StepAnswer?) throws {
        let type: StepType
        let value: PlanDocumentDTO.Value
        switch (step.content, answer) {
        case (.info, _), (.summary, _):
            return nil
        case let (.singleChoice, .option(option)):
            type = .singleChoice
            value = PlanDocumentDTO.Value(option: option.rawValue)
        case let (.multiChoice(choice), .options(selected)):
            // In the order of the flow, so the same answers give the same document in every app.
            type = .multiChoice
            value = PlanDocumentDTO.Value(options: choice.options.map(\.id).filter(selected.contains).map(\.rawValue))
        case let (.input, .decimal(number)):
            type = .input
            value = PlanDocumentDTO.Value(decimal: NSDecimalNumber(decimal: number).stringValue)
        default:
            throw PlanDocumentDTO.UnusableAnswer(step: step.id)
        }
        self.init(step: step.id.rawValue, type: type.rawValue, value: value)
    }
}
