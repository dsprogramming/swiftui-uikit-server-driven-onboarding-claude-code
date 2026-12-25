import CourierDomain
import Foundation

func makeFlow(_ steps: [FlowStep], revision: String = "test") throws -> FlowDefinition {
    try FlowDefinition(revision: revision, language: "en", drafts: steps.map {
        StepDraft(id: $0.id, isRequired: true, step: .success($0))
    })
}

func makeInfo(_ id: String) -> FlowStep {
    FlowStep(id: OnboardingStepID(id), title: id, content: .info(InfoContent()))
}

func makeChoice(_ id: String, of options: [String], when conditions: [ChoiceCondition] = []) -> FlowStep {
    FlowStep(
        id: OnboardingStepID(id),
        title: id,
        conditions: conditions,
        content: .singleChoice(SingleChoiceContent(label: id, options: options.map { ChoiceOption(id: OptionID($0), title: $0) }))
    )
}

func makeInput(minimum: Decimal = 5, decimals: Int = 2) -> InputContent {
    InputContent(label: "Hours", field: "Hours per week", unit: "hours", minimum: minimum, maximum: 60, decimals: decimals)
}

func makeSummary(estimate: Estimate? = nil) -> FlowStep {
    FlowStep(id: OnboardingStepID("plan"), title: "Plan", content: .summary(SummaryContent(
        estimate: estimate,
        completion: CompletionContent(title: "Ready")
    )))
}

func only(_ options: String..., of step: String) -> ChoiceCondition {
    ChoiceCondition(step: OnboardingStepID(step), isOneOf: Set(options.map(OptionID.init)))
}
