/// What the app can start with.
public enum LoadedFlow: Equatable, Sendable {
    case ready(FlowDefinition)

    /// The flow has a required step this app cannot show, so going on without it would lose a question.
    case updateRequired
}
