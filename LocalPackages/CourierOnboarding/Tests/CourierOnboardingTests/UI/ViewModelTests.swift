import CourierDomain
import CourierUI
import Foundation
import Testing

@MainActor
@Suite("Onboarding view models")
struct ViewModelTests {
    private let options = ["bag", "mount", "helmet"].map { ChoiceOption(id: OptionID($0), title: $0) }

    @Test("A choice of one needs a selection, and another option replaces it")
    func selectsOne() {
        // Given
        var answers: [StepAnswer] = []
        let model = ChoiceViewModel(SingleChoiceContent(label: "Item", options: options), answer: nil) { answers.append($0) }

        // When
        model.continueTapped()
        model.tap(options[0])
        model.tap(options[1])
        model.continueTapped()

        // Then
        #expect(answers == [.option(OptionID("mount"))])
        #expect(!model.isSelected(options[0]))
    }

    @Test("A choice of several continues only with enough options, and a second tap takes one back")
    func selectsSeveral() {
        // Given
        var answers: [StepAnswer] = []
        let content = MultiChoiceContent(label: "Items", options: options, minimumSelected: 2)
        let model = ChoiceViewModel(content, answer: nil) { answers.append($0) }

        // When
        model.tap(options[0])
        model.tap(options[1])
        model.tap(options[0])
        model.continueTapped()

        // Then
        #expect(answers.isEmpty)
        #expect(!model.canContinue)

        // When
        model.tap(options[2])
        model.continueTapped()

        // Then
        #expect(answers == [.options([OptionID("mount"), OptionID("helmet")])])
    }

    @Test("A choice of several that needs none may stay empty")
    func acceptsNoSelection() {
        var answers: [StepAnswer] = []
        let content = MultiChoiceContent(label: "Items", options: options, minimumSelected: 0)

        ChoiceViewModel(content, answer: nil) { answers.append($0) }.continueTapped()

        #expect(answers == [.options([])])
    }

    @Test("An earlier answer is there again")
    func restoresAnswers() {
        let one = ChoiceViewModel(SingleChoiceContent(label: "", options: options), answer: .option(OptionID("bag"))) { _ in }
        let several = ChoiceViewModel(
            MultiChoiceContent(label: "", options: options, minimumSelected: 1),
            answer: .options([OptionID("bag"), OptionID("helmet")])
        ) { _ in }
        let input = makeInputModel(answer: .decimal(12.5))

        #expect(one.selected == [OptionID("bag")])
        #expect(several.selected == [OptionID("bag"), OptionID("helmet")])
        #expect(input.text == "12.5")
    }

    @Test("A wrong number stays on the screen with its reason, and typing removes the reason")
    func reportsAWrongNumber() {
        // Given
        var answers: [StepAnswer] = []
        let model = makeInputModel { answers.append($0) }

        // When
        model.textChanged("2")
        model.continueTapped()

        // Then
        #expect(model.error == .outOfRange(minimum: 5, maximum: 60))
        #expect(answers.isEmpty)

        // When
        model.textChanged("20")
        #expect(model.error == nil)
        model.continueTapped()

        // Then
        #expect(answers == [.decimal(20)])
    }

    private func makeInputModel(
        answer: StepAnswer? = nil,
        onContinue: @escaping (StepAnswer) -> Void = { _ in }
    ) -> InputViewModel {
        InputViewModel(
            makeInput(),
            answer: answer,
            parser: DecimalInputParser(locale: Locale(identifier: "en_US")),
            onContinue: onContinue
        )
    }
}
