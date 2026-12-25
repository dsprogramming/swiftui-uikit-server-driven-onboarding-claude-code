/// One step of a flow: the texts come from the flow, and the type decides the screen and the answer.
public struct FlowStep: Equatable, Sendable {
    public let id: OnboardingStepID
    public let title: String
    public let text: String?
    public let picture: StepPicture?
    /// Every line has to be true for the step to be shown; without lines, everybody sees it.
    public let conditions: [ChoiceCondition]
    public let content: StepContent

    public init(
        id: OnboardingStepID,
        title: String,
        text: String? = nil,
        picture: StepPicture? = nil,
        conditions: [ChoiceCondition] = [],
        content: StepContent
    ) {
        self.id = id
        self.title = title
        self.text = text
        self.picture = picture
        self.conditions = conditions
        self.content = content
    }
}
