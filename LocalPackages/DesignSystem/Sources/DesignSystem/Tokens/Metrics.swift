import CoreGraphics

/// Corner radii the design names.
public enum Radius {
    public static let card: CGFloat = 28

    public static let button: CGFloat = 30
}

/// Fixed control sizes. Heights are minimums, so a control grows when Dynamic Type needs more room.
public enum Size {
    /// The smallest side of anything a courier taps.
    public static let minimumTouchTarget: CGFloat = 44

    public static let button: CGFloat = 60

    public static let selectionCard: CGFloat = 92

    public static let highlightCard: CGFloat = 112

    public static let featureRow: CGFloat = 60

    public static let summaryRow: CGFloat = 50

    public static let selectionMark: CGFloat = 26

    public static let selectionBorder: CGFloat = 2

    public static let divider: CGFloat = 1
}

/// Facts about the system navigation bar that the layout has to account for.
public enum NavigationBarMetrics {
    /// Empty space the bar keeps under its 44-point Back control: ten points since iOS 26, none before.
    public static var spaceBelowBack: CGFloat {
        if #available(iOS 26, macOS 26, *) { 10 } else { 0 }
    }
}
