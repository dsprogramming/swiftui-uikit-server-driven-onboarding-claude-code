extension StepStatus {
    var message: String? {
        switch value {
        case .normal, .sending: nil
        case .notSent: "The plan was not sent. Your answers are still here, so you can try again."
        case .rejected: "This answer was not accepted. Change it, then send the plan again."
        case .flowChanged: "The questions have changed. Check your answers before you send the plan."
        }
    }
}
