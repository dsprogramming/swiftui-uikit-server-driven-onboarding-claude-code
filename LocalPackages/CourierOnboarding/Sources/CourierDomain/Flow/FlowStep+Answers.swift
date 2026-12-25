extension FlowStep {
    var asksSomething: Bool {
        switch content {
        case .singleChoice, .multiChoice, .input: true
        case .info, .summary: false
        }
    }

    /// Whether an answer given to another version of this step is still a valid one.
    func accepts(_ answer: StepAnswer) -> Bool {
        switch (content, answer) {
        case let (.singleChoice(choice), .option(option)):
            choice.options.contains { $0.id == option }
        case let (.multiChoice(choice), .options(selected)):
            selected.count >= choice.minimumSelected && selected.isSubset(of: choice.options.map(\.id))
        case let (.input(input), .decimal(number)):
            input.problem(with: number) == nil
        default:
            false
        }
    }
}
