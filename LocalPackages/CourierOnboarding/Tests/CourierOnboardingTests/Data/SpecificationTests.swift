@testable import CourierData
import CourierDomain
import Foundation
import Testing

@Suite("Flow specification")
struct SpecificationTests {
    @Test("The examples are in the test bundle and name the commit they come from")
    func findsTheExamples() throws {
        let commit = try #require(Bundle.module.url(forResource: "COMMIT", withExtension: nil, subdirectory: "Specification"))

        #expect(SpecificationExample.flows.count > 50)
        #expect(SpecificationExample.plans.count > 20)
        #expect(try String(contentsOf: commit, encoding: .utf8).count == 41)
    }

    @Test("The app has every icon and picture of the vocabulary, and no other")
    func knowsTheVocabulary() throws {
        let file = try #require(Bundle.module.url(forResource: "vocabulary", withExtension: "json", subdirectory: "Specification"))
        let vocabulary = try JSONDecoder().decode(Vocabulary.self, from: Data(contentsOf: file))

        #expect(vocabulary.icons.compactMap(StepIcon.init(wireName:)).count == vocabulary.icons.count)
        #expect(Set(vocabulary.icons.compactMap(StepIcon.init(wireName:))) == Set(StepIcon.allCases))
        #expect(vocabulary.pictures.compactMap(StepPicture.init(wireName:)).count == vocabulary.pictures.count)
        #expect(Set(vocabulary.pictures.compactMap(StepPicture.init(wireName:))) == Set(StepPicture.allCases))
    }

    @Test("Every flow gives the result the specification expects", arguments: SpecificationExample.flows)
    func readsAFlow(_ example: SpecificationExample) throws {
        let expected = try example.decode(ExpectedReading.self).read

        #expect(try Reading { try example.readFlow() } == expected)
    }

    @Test("Every plan follows the path of the specification and gets its estimate", arguments: SpecificationExample.plans)
    func followsAPlan(_ example: SpecificationExample) throws {
        let plan = try example.decode(ExpectedPlan.self)
        let flow = try SpecificationExample.flow(plan.flow)
        let answers = try plan.typedAnswers()

        #expect(flow.path(for: answers).map(\.id.rawValue) == plan.path)
        #expect(flow.estimate(for: answers) == plan.document.shown.estimate)
        #expect(flow.skipped.map(\.id.rawValue) == plan.document.skipped.map(\.step))
    }

    @Test("Every plan becomes exactly the document of the specification", arguments: SpecificationExample.plans)
    func buildsTheDocument(_ example: SpecificationExample) throws {
        // Given
        let plan = try example.decode(ExpectedPlan.self)
        let submission = PlanSubmission(
            id: plan.submissionId,
            flow: try SpecificationExample.flow(plan.flow),
            answers: try plan.typedAnswers()
        )

        // When
        let document = try JSONEncoder().encode(PlanDocumentDTO(submission, appVersion: plan.client.appVersion))

        // Then
        #expect(try JSONSerialization.jsonObject(with: document) as? NSDictionary == example.expectedDocument())
    }

    @Test("Going through a plan step by step reaches the same end", arguments: SpecificationExample.plans)
    func goesThroughAPlan(_ example: SpecificationExample) throws {
        // Given
        let plan = try example.decode(ExpectedPlan.self)
        let answers = try plan.typedAnswers()
        var progress = FlowProgress(try SpecificationExample.flow(plan.flow))

        // When
        var visited = [progress.currentStep.id.rawValue]
        while let step = progress.advance(with: answers[progress.currentStep.id]) {
            visited.append(step.id.rawValue)
        }

        // Then
        #expect(visited == plan.path)
        #expect(progress.flow.estimate(for: progress.answers) == plan.document.shown.estimate)
    }
}

// MARK: - The shape of the examples

private struct Vocabulary: Decodable {
    let icons: [String]
    let pictures: [String]
}

private struct ExpectedReading: Decodable {
    let read: Reading
}

/// What the app says about a flow, in the words of the specification.
private struct Reading: Decodable, Equatable {
    struct Skipped: Decodable, Equatable {
        let step: String
        let reason: String
    }

    var error: String?
    var step: String?
    var reason: String?
    var steps: [String]?
    var skipped: [Skipped]?

    init(_ read: () throws -> FlowDefinition) throws {
        do {
            let flow = try read()
            steps = flow.steps.map(\.id.rawValue)
            skipped = flow.skipped.map { Skipped(step: $0.id.rawValue, reason: Self.name(of: $0.reason)) }
        } catch let failure as FlowError {
            switch failure {
            case .unsupportedVersion: error = "unsupported_version"
            case .malformed: error = "malformed"
            case .duplicateID: error = "duplicate_id"
            case .invalidStructure: error = "invalid_structure"
            case let .updateRequired(id, why):
                error = "update_required"
                step = id?.rawValue
                reason = Self.name(of: why)
            }
        }
    }

    private static func name(of reason: SkippedStep.Reason) -> String {
        switch reason {
        case .unsupported: "unsupported"
        case .malformed: "malformed"
        case .dependencySkipped: "dependency_skipped"
        }
    }
}

private struct ExpectedPlan: Decodable {
    struct Answer: Decodable {
        let option: String?
        let options: [String]?
        let decimal: String?

        var typed: StepAnswer? {
            if let option { return .option(OptionID(option)) }
            if let options { return .options(Set(options.map(OptionID.init))) }
            return decimal.flatMap { Decimal(string: $0) }.map(StepAnswer.decimal)
        }
    }

    struct Skipped: Decodable { let step: String }
    struct Shown: Decodable { let estimate: Int? }

    struct Document: Decodable {
        let skipped: [Skipped]
        let shown: Shown
    }

    struct Client: Decodable { let appVersion: String }

    let flow: String
    let submissionId: UUID
    let client: Client
    let answers: [String: Answer]
    let path: [String]
    let document: Document

    func typedAnswers() throws -> FlowAnswers {
        var typed: FlowAnswers = [:]
        for (step, answer) in answers {
            let value: StepAnswer = try #require(answer.typed)
            typed[OnboardingStepID(step)] = value
        }
        return typed
    }
}
