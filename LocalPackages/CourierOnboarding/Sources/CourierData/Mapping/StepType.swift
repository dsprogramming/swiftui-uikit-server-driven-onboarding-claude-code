/// The type of a step, in the flow and in the answers.
enum StepType: String {
    case info
    case singleChoice = "single_choice"
    case multiChoice = "multi_choice"
    case input
    case summary
}
