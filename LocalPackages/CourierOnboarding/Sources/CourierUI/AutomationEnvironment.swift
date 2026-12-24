/// Launch settings that only end-to-end automation uses, shared by the app and the suite that launches it.
///
/// The composition root reads them in debug builds only, so a release build cannot be steered by a launch setting.
public enum AutomationEnvironment {
    /// Set to `off`, it makes every screen change at once, so a scenario waits for the app and never for an animation.
    public static let animationsKey = "ROUTEREADY_ANIMATIONS"
    public static let off = "off"
}
