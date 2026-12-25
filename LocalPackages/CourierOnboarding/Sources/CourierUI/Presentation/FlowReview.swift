import CourierDomain
import DesignSystem

/// The answers and the estimate in the words of the flow, for the summary and for the screen after it.
struct FlowReview: Equatable {
    struct Row: Equatable, Identifiable {
        let id: OnboardingStepID
        let label: String
        let value: String
        let icon: Icon

        /// Whether the value makes sense without its label, which a count such as "4 of 4" does not.
        let standsAlone: Bool
    }

    struct Total: Equatable {
        let caption: String
        let value: String
    }

    let rows: [Row]

    /// Absent when the flow estimates nothing.
    let total: Total?

    /// Only the steps on the path count, so an answer left behind by an earlier choice is not shown.
    init(_ progress: FlowProgress) {
        rows = progress.flow.path(for: progress.answers).compactMap { step in
            progress.answers[step.id].flatMap { Row(step, answer: $0) }
        }
        total = progress.flow.summary.estimate.flatMap { estimate in
            progress.flow.estimate(for: progress.answers).map { count in
                Total(caption: estimate.caption, value: "\(count) \(count == 1 ? estimate.unit.one : estimate.unit.other)")
            }
        }
    }
}

private extension FlowReview.Row {
    init?(_ step: FlowStep, answer: StepAnswer) {
        switch (step.content, answer) {
        case let (.singleChoice(content), .option(id)):
            guard let option = content.options.first(where: { $0.id == id }) else { return nil }
            self.init(id: step.id, label: content.label, value: option.title, icon: Icon(option.icon), standsAlone: true)
        case let (.multiChoice(content), .options(selected)):
            let count = "\(selected.count) of \(content.options.count)"
            self.init(id: step.id, label: content.label, value: count, icon: Icon(content.icon), standsAlone: false)
        case let (.input(content), .decimal(number)):
            let value = "\(number.plainText) \(content.unit)"
            self.init(id: step.id, label: content.label, value: value, icon: Icon(content.icon), standsAlone: true)
        default:
            return nil
        }
    }
}
