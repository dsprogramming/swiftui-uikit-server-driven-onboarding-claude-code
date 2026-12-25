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

    @Test("Only a step already passed has a position to go back to")
    func findsAStepBehind() throws {
        var progress = FlowProgress(try makeFlow())
        _ = progress.advance()
        #expect(progress.depth(of: transport) == nil)

        _ = progress.advance(with: car)

        #expect(progress.depth(of: transport) == 1)
        #expect(progress.depth(of: OnboardingStepID("hours")) == nil)
    }

    /// Only a car is asked for a permit.
    private func makeFlow() throws -> FlowDefinition {
        try CourierOnboardingTests.makeFlow([
            makeInfo("welcome"),
            makeChoice("transport", of: ["bicycle", "car"]),
            makeChoice("permit", of: ["yes", "no"], when: [only("car", of: "transport")]),
            FlowStep(id: OnboardingStepID("hours"), title: "Hours", content: .input(makeInput())),
            makeSummary()
        ])
    }
}
