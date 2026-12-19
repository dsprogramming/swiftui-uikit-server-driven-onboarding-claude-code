import SwiftUI

/// Colours checked against the contrast audit that `AccessibilityAuditTests` runs on every screen.
public enum AccessibleColor {
    /// White text on this blue is 6.4:1, and the button edge is 3.2:1 against black.
    public static let accent = Color(red: 0, green: 95.0 / 255.0, blue: 175.0 / 255.0)

    /// Secondary copy keeps a softer weight while staying above 4.5:1 on the system background.
    public static let secondaryText = Color.primary.opacity(0.8)
}
