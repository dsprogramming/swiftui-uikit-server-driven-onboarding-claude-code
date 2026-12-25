import Foundation

/// What a step shows and asks, for each of the five types an app knows.
public enum StepContent: Equatable, Sendable {
    case info(InfoContent)
    case singleChoice(SingleChoiceContent)
    case multiChoice(MultiChoiceContent)
    case input(InputContent)
    case summary(SummaryContent)
}

public struct InfoContent: Equatable, Sendable {
    public let points: [InfoPoint]
    public let button: String?

    public init(points: [InfoPoint] = [], button: String? = nil) {
        self.points = points
        self.button = button
    }
}

public struct InfoPoint: Equatable, Sendable {
    public let title: String
    public let icon: StepIcon?

    public init(title: String, icon: StepIcon? = nil) {
        self.title = title
        self.icon = icon
    }
}

public struct ChoiceOption: Equatable, Sendable {
    public let id: OptionID
    public let title: String
    public let icon: StepIcon?

    public init(id: OptionID, title: String, icon: StepIcon? = nil) {
        self.id = id
        self.title = title
        self.icon = icon
    }
}

public struct SingleChoiceContent: Equatable, Sendable {
    /// The short name of the question on the summary.
    public let label: String
    public let options: [ChoiceOption]

    public init(label: String, options: [ChoiceOption]) {
        self.label = label
        self.options = options
    }
}

public struct MultiChoiceContent: Equatable, Sendable {
    public let label: String
    public let icon: StepIcon?
    public let options: [ChoiceOption]
    public let minimumSelected: Int
    /// The text of a second button, which leads back to the choice in the first line of the condition.
    public let changeButton: String?

    public init(label: String, icon: StepIcon? = nil, options: [ChoiceOption], minimumSelected: Int, changeButton: String? = nil) {
        self.label = label
        self.icon = icon
        self.options = options
        self.minimumSelected = minimumSelected
        self.changeButton = changeButton
    }
}

/// Asks to type a number; it is the only format of an input so far.
public struct InputContent: Equatable, Sendable {
    public let label: String
    public let icon: StepIcon?
    public let field: String
    public let placeholder: String?
    public let unit: String
    public let minimum: Decimal
    public let maximum: Decimal
    /// How many digits the answer may have after the point.
    public let decimals: Int

    public init(
        label: String,
        icon: StepIcon? = nil,
        field: String,
        placeholder: String? = nil,
        unit: String,
        minimum: Decimal,
        maximum: Decimal,
        decimals: Int
    ) {
        self.label = label
        self.icon = icon
        self.field = field
        self.placeholder = placeholder
        self.unit = unit
        self.minimum = minimum
        self.maximum = maximum
        self.decimals = decimals
    }
}

public struct SummaryContent: Equatable, Sendable {
    public let estimate: Estimate?
    public let note: String?
    public let completion: CompletionContent

    public init(estimate: Estimate? = nil, note: String? = nil, completion: CompletionContent) {
        self.estimate = estimate
        self.note = note
        self.completion = completion
    }
}

/// The texts of the last screen, which replaces the flow.
public struct CompletionContent: Equatable, Sendable {
    public let title: String
    public let text: String?
    public let picture: StepPicture?
    public let button: String?

    public init(title: String, text: String? = nil, picture: StepPicture? = nil, button: String? = nil) {
        self.title = title
        self.text = text
        self.picture = picture
        self.button = button
    }
}
