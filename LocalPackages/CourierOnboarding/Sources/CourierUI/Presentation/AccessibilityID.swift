/// Stable identities for user-interface automation.
///
/// They are structural rather than descriptive so an end-to-end test never depends on screen copy.
/// That keeps the suite working when wording changes and when localization arrives under TD3.
public enum AccessibilityID {
    /// Identifies which step is on screen without reading its title.
    ///
    /// Two choice screens are otherwise indistinguishable, because both present a list of options.
    public enum Screen: String, Sendable {
        case welcome
        case transportMode
        case equipmentReadiness
        case serviceArea
        case weeklyHours
        case capacitySummary

        /// Follows the flow rather than belonging to it, so configuration can neither move nor drop it.
        case setupComplete

        public var identifier: String {
            "onboarding.screen.\(rawValue)"
        }
    }

    public static let primaryAction = "onboarding.primaryAction"

    public static let secondaryAction = "onboarding.secondaryAction"

    public static let capacityEstimate = "onboarding.capacityEstimate"

    /// Shared prefix of every selectable row, so automation can count rows without knowing how many exist.
    public static let optionPrefix = "onboarding.option."

    /// A selectable row, counted from the top of the list the configuration produced.
    ///
    /// Both the choice screens and the equipment screen present such rows, so one identity covers them.
    public static func option(_ index: Int) -> String {
        "\(optionPrefix)\(index)"
    }
}
