import CourierDomain
import Testing

@Suite("Progress through a flow")
struct FlowProgressTests {
    private let transport = OnboardingStepID("transport")
    private let bicycle = StepAnswer.option(OptionID("bicycle"))
    private let car = StepAnswer.option(OptionID("car"))

    @Test("Back after a skipped step returns to the step before it, and Continue goes on from there")
    func goesBackPastASkippedStep() throws {
        // Given
        var progress = FlowProgress(try makeFlow())
        _ = progress.advance()
        #expect(progress.advance(with: bicycle)?.id == OnboardingStepID("hours"))
        #expect(progress.advance(with: .decimal(20))?.id == OnboardingStepID("plan"))

        // When
        progress.rewind(to: 2)

        // Then
        #expect(progress.currentStep.id == OnboardingStepID("hours"))
        #expect(progress.advance(with: .decimal(30))?.id == OnboardingStepID("plan"))
        #expect(progress.depth == 3)
    }

    @Test("A step that left the path keeps its answer, and the answer counts again when the step returns")
    func keepsTheAnswerOfAStepOffThePath() throws {
        // Given
        let flow = try makeFlow()
        let permit = OnboardingStepID("permit")
        var progress = FlowProgress(flow)
        _ = progress.advance()
        #expect(progress.advance(with: car)?.id == permit)
        _ = progress.advance(with: .option(OptionID("yes")))

        // When
        progress.rewind(to: 1)
        _ = progress.advance(with: bicycle)

        // Then
        #expect(progress.answers[permit] == .option(OptionID("yes")))
        #expect(!flow.path(for: progress.answers).map(\.id).contains(permit))

        // When
        progress.rewind(to: 1)

        // Then
        #expect(progress.advance(with: car)?.id == permit)
        #expect(progress.answers[permit] == .option(OptionID("yes")))
    }

    @Test("Starting again discards every answer")
    func restarts() throws {
        var progress = FlowProgress(try makeFlow())
        _ = progress.advance()
        _ = progress.advance(with: car)

        progress.restart()

        #expect(progress.depth == 0)
        #expect(progress.answers.isEmpty)
    }

    @Test("The last step has no next one, and Back never goes in front of the first")
    func staysInsideTheFlow() throws {
        var progress = FlowProgress(try makeFlow())
        while progress.advance(with: progress.currentStep.id == transport ? bicycle : nil) != nil {}

        #expect(progress.currentStep.id == OnboardingStepID("plan"))
        progress.rewind(to: -1)
        #expect(progress.currentStep.id == OnboardingStepID("welcome"))
        progress.rewind(to: 2)
        #expect(progress.depth == 0)
    }

    /// Only a car is asked for a permit.
    private func makeFlow() throws -> FlowDefinition {
        let steps = [
            FlowStep(id: OnboardingStepID("welcome"), title: "Welcome", content: .info(InfoContent())),
            FlowStep(id: transport, title: "Transport", content: .singleChoice(choice("bicycle", "car"))),
            FlowStep(
                id: OnboardingStepID("permit"),
                title: "Permit",
                conditions: [ChoiceCondition(step: transport, isOneOf: [OptionID("car")])],
                content: .singleChoice(choice("yes", "no"))
            ),
            FlowStep(id: OnboardingStepID("hours"), title: "Hours", content: .input(InputContent(
                label: "Hours", field: "Hours", unit: "hours", minimum: 5, maximum: 60, decimals: 2
            ))),
            FlowStep(id: OnboardingStepID("plan"), title: "Plan", content: .summary(SummaryContent(
                completion: CompletionContent(title: "Ready")
            )))
        ]
        return try FlowDefinition(revision: "test", language: "en", drafts: steps.map {
            StepDraft(id: $0.id, isRequired: true, step: .success($0))
        })
    }

    private func choice(_ options: String...) -> SingleChoiceContent {
        SingleChoiceContent(label: "Choice", options: options.map { ChoiceOption(id: OptionID($0), title: $0) })
    }
}
