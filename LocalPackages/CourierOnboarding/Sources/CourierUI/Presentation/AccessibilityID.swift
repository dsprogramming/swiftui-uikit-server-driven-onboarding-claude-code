/// Stable identities for user-interface automation.
///
/// They are structural rather than descriptive so an end-to-end test never depends on screen copy.
/// That keeps the suite working when wording changes and when localization arrives under TD3.
public enum AccessibilityID {
    /// Identifies which screen is shown without reading its title.
    ///
    /// Two choice screens are otherwise indistinguishable, because both present a list of options.
    public enum Screen: Hashable, Sendable {
        /// A step, by its ID in the flow; it is text here, because automation does not link the domain.
        case step(String)

        /// Follows the flow rather than belonging to it, so a flow can neither move nor drop it.
        case completion

        /// Shown instead of a flow that has a required step this app does not know.
        case updateRequired

        public var identifier: String {
            switch self {
            case let .step(id): "onboarding.step.\(id)"
            case .completion: "onboarding.screen.completion"
            case .updateRequired: "onboarding.screen.updateRequired"
            }
        }
    }

    public static let primaryAction = "onboarding.primaryAction"

    public static let secondaryAction = "onboarding.secondaryAction"

    public static let estimate = "onboarding.estimate"

    /// Says that the plan was not sent, or what has to be corrected first.
    public static let message = "onboarding.message"

    /// Shared prefix of every selectable row, so automation can count rows without knowing how many exist.
    public static let optionPrefix = "onboarding.option."

    /// A selectable row, counted from the top of the list the flow gave.
    public static func option(_ index: Int) -> String {
        "\(optionPrefix)\(index)"
    }
}
