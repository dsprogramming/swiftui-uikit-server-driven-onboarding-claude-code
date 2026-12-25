import CourierDomain
import Foundation

/// One step of version 2; it never fails to decode, because a step the app cannot read may be optional.
struct FlowStepDTO: Decodable {
    /// The ID as it was sent, even when it is not a valid one.
    let sentID: String?
    let draft: StepDraft

    init(from decoder: any Decoder) {
        let fields = try? decoder.container(keyedBy: FlowField.self)
        sentID = try? fields?.decode(String.self, forKey: .id)
        let id = sentID.flatMap { $0.isFlowIdentifier ? OnboardingStepID($0) : nil }
        draft = StepDraft(
            id: id,
            // A step that does not say whether it is required counts as required, because skipping it could lose a question.
            isRequired: (try? fields?.decode(Bool.self, forKey: .required)) ?? true,
            step: Self.read(id: id, fields: fields)
        )
    }

    private static func read(id: OnboardingStepID?, fields: FlowFields?) -> Result<FlowStep, SkippedStep.Reason> {
        guard let id, let fields, let name = try? fields.decode(String.self, forKey: .type) else { return .failure(.malformed) }
        do {
            // The type and the format come first: nobody can judge the parameters of something the app does not know.
            guard let type = StepType(rawValue: name) else { throw SkippedStep.Reason.unsupported }
            let content = try content(type: type, fields: fields)
            _ = try fields.decode(Bool.self, forKey: .required)
            return .success(FlowStep(
                id: id,
                title: try fields.text(.title),
                text: try fields.optionalText(.text),
                picture: fields.picture(.picture),
                conditions: fields.contains(.when) ? try fields.list(.when, condition) : [],
                content: content
            ))
        } catch let reason as SkippedStep.Reason {
            return .failure(reason)
        } catch {
            return .failure(.malformed)
        }
    }

    private static func condition(_ fields: FlowFields) throws -> ChoiceCondition {
        let options = try fields.decode([String].self, forKey: .isOneOf)
        guard !options.isEmpty, options.allSatisfy(\.isFlowIdentifier), Set(options).count == options.count else {
            throw fields.wrong(.isOneOf)
        }
        return ChoiceCondition(step: OnboardingStepID(try fields.identifier(.step)), isOneOf: Set(options.map(OptionID.init)))
    }

    private static func content(type: StepType, fields: FlowFields) throws -> StepContent {
        switch type {
        case .info: .info(try info(fields))
        case .singleChoice: .singleChoice(try singleChoice(try fields.fields(.params)))
        case .multiChoice: .multiChoice(try multiChoice(try fields.fields(.params)))
        case .input: .input(try input(try fields.fields(.params)))
        case .summary: .summary(try summary(try fields.fields(.params)))
        }
    }

    private static func info(_ fields: FlowFields) throws -> InfoContent {
        guard fields.contains(.params) else { return InfoContent() }
        let params = try fields.fields(.params)
        return InfoContent(
            points: params.contains(.points)
                ? try params.list(.points) { InfoPoint(title: try $0.text(.title), icon: $0.icon(.icon)) }
                : [],
            button: try params.optionalText(.button)
        )
    }

    private static func option(_ fields: FlowFields) throws -> ChoiceOption {
        ChoiceOption(id: OptionID(try fields.identifier(.id)), title: try fields.text(.title), icon: fields.icon(.icon))
    }

    private static func singleChoice(_ params: FlowFields) throws -> SingleChoiceContent {
        SingleChoiceContent(label: try params.text(.label), options: try params.list(.options, option))
    }

    private static func multiChoice(_ params: FlowFields) throws -> MultiChoiceContent {
        MultiChoiceContent(
            label: try params.text(.label),
            icon: params.icon(.icon),
            options: try params.list(.options, option),
            minimumSelected: try params.integer(.minimumSelected, in: 0...),
            changeButton: try params.optionalText(.changeButton)
        )
    }

    private static func input(_ params: FlowFields) throws -> InputContent {
        guard try params.decode(String.self, forKey: .format) == "decimal" else { throw SkippedStep.Reason.unsupported }
        return InputContent(
            label: try params.text(.label),
            icon: params.icon(.icon),
            field: try params.text(.field),
            placeholder: try params.optionalText(.placeholder),
            unit: try params.text(.unit),
            minimum: try params.decimal(.minimum),
            maximum: try params.decimal(.maximum),
            decimals: try params.integer(.decimals, in: 0...6)
        )
    }

    private static func summary(_ params: FlowFields) throws -> SummaryContent {
        let completion = try params.fields(.completion)
        return SummaryContent(
            estimate: params.contains(.estimate) ? try estimate(try params.fields(.estimate)) : nil,
            note: try params.optionalText(.note),
            completion: CompletionContent(
                title: try completion.text(.title),
                text: try completion.optionalText(.text),
                picture: completion.picture(.picture),
                button: try completion.optionalText(.button)
            )
        )
    }

    private static func estimate(_ fields: FlowFields) throws -> Estimate {
        let unit = try fields.fields(.unit)
        return Estimate(
            caption: try fields.text(.caption),
            unit: Estimate.Unit(one: try unit.text(.one), other: try unit.text(.other)),
            base: try fields.decimal(.base),
            factors: try fields.list(.factors) { factor in
                Estimate.Factor(
                    step: OnboardingStepID(try factor.identifier(.step)),
                    multipliers: factor.contains(.by) ? try multipliers(factor) : nil
                )
            }
        )
    }

    private static func multipliers(_ factor: FlowFields) throws -> [OptionID: Decimal] {
        var multipliers: [OptionID: Decimal] = [:]
        for (option, text) in try factor.decode([String: String].self, forKey: .by) {
            guard let value = text.flowDecimal else { throw factor.wrong(.by) }
            multipliers[OptionID(option)] = value
        }
        return multipliers
    }
}
