import CourierDomain

extension SkippedStep.Reason {
    var wireName: String {
        switch self {
        case .unsupported: "unsupported"
        case .malformed: "malformed"
        case .dependencySkipped: "dependency_skipped"
        }
    }
}
