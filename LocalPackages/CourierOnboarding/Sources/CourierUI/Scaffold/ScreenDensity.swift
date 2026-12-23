import CoreGraphics
import DesignSystem

/// How much air a screen keeps around its title and description.
enum ScreenDensity {
    case regular

    /// For the screens that show an information card.
    case compact

    /// For the summary, which has the most content to fit.
    case tight

    var titleTop: CGFloat {
        self == .tight ? Spacing.titleTopCompact : Spacing.titleTop
    }

    var descriptionToContent: CGFloat {
        self == .regular ? Spacing.descriptionToContent : Spacing.descriptionToContentCompact
    }
}
