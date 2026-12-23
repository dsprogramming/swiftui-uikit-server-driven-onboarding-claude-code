import SwiftUI

/// How a screen arranges its picture, its text, and its controls in the window it has.
///
/// The choice depends on the size class and the window, never on a device model or an orientation,
/// so a resized window, an unfolded phone, and a tablet all follow the same rules.
public struct ScreenLayout: Equatable, Sendable {
    public enum Arrangement: Sendable {
        /// One column with stacked buttons, on most phones.
        case column

        /// One column with buttons side by side, for a window that is short.
        case shortColumn

        /// The picture and the title on the leading half, the controls on the trailing half.
        case split

        /// The picture across the top and a centred column under it.
        case stacked
    }

    public let arrangement: Arrangement

    /// Whether the window is tablet-sized, which gives larger titles and wider columns.
    public let isRoomy: Bool

    private let isRegularWidth: Bool
    private let isWiderThanTall: Bool
    private let usesLargeText: Bool

    /// - Parameter usesLargeText: At accessibility text sizes the words need the whole width, so the picture gives it up.
    public init(window: CGSize, isRegularWidth: Bool, usesLargeText: Bool) {
        self.isRegularWidth = isRegularWidth
        self.usesLargeText = usesLargeText
        isWiderThanTall = window.width > window.height
        if isRegularWidth, !usesLargeText {
            arrangement = isWiderThanTall ? .split : .stacked
        } else {
            arrangement = window.height < Self.shortWindow ? .shortColumn : .column
        }
        isRoomy = min(window.width, window.height) >= Self.roomySide
    }

    /// Follows the window and not the arrangement, so a title never gets smaller when large text removes the picture.
    public var titleStyle: TextStyle {
        guard isRegularWidth else { return .screenTitle }
        guard isRoomy else { return .screenTitleMedium }
        return isWiderThanTall ? .screenTitleExtraLarge : .screenTitleLarge
    }

    public var descriptionStyle: TextStyle {
        isRoomy && isRegularWidth ? .descriptionLarge : .description
    }

    /// The widest the text and the controls become.
    public var contentWidth: CGFloat {
        arrangement == .split ? 440 : 520
    }

    /// What to add on both sides of the content.
    ///
    /// An inset on one side, such as the bar of an unfolded phone, already counts as the margin of that side.
    /// Beside a picture the leading side is the middle of the window, which has no inset.
    public func contentMargins(insets: EdgeInsets) -> EdgeInsets {
        let margin = arrangement == .split ? Spacing.besideFold : Spacing.screenEdge
        return EdgeInsets(
            top: 0,
            leading: arrangement == .split ? margin : max(0, margin - insets.leading),
            bottom: 0,
            trailing: max(0, margin - insets.trailing)
        )
    }

    /// What to add on both sides of the title on the leading half.
    public func titleMargins(insets: EdgeInsets) -> EdgeInsets {
        EdgeInsets(top: 0, leading: max(0, (isRoomy ? 56 : 40) - insets.leading), bottom: 0, trailing: Spacing.besideFold)
    }

    public var buttonsToSafeArea: CGFloat {
        arrangement == .stacked && isRoomy ? 48 : Spacing.buttonsToSafeArea
    }

    public var isColumn: Bool {
        arrangement == .column || arrangement == .shortColumn
    }

    /// Whether the buttons stay at the bottom while the content scrolls above them.
    ///
    /// Beside a picture they follow the content instead, until a long list would push them off the screen.
    /// - Parameter safeHeight: The height of the window without its bars and the keyboard.
    public func pinsButtons(contentHeight: CGFloat, buttonsHeight: CGFloat, safeHeight: CGFloat) -> Bool {
        guard arrangement == .split else { return true }
        return contentHeight + buttonsHeight + 2 * Spacing.contentToButtonsBesidePicture > safeHeight
    }

    /// Whether a title leaves room for a scene behind it.
    ///
    /// This does not depend on whether the scene fits, because the title would otherwise wrap differently and change the answer.
    public var reservesSceneBehindTitle: Bool {
        arrangement == .column && !usesLargeText
    }

    /// Whether the scene behind the title shows, which is only while nothing has to scroll under it.
    /// - Parameter controlsHeight: What the text, the controls, and the buttons need.
    public func showsSceneBehindTitle(controlsHeight: CGFloat, safeHeight: CGFloat) -> Bool {
        reservesSceneBehindTitle && controlsHeight <= safeHeight
    }

    /// Height of the picture across the top of a stacked screen, measured from the top of the window.
    ///
    /// The picture takes what the controls leave, between a small and a large share of the window.
    /// While the device is partly folded, it ends at the fold instead, so nothing crosses it.
    /// - Parameter controlsHeight: What the text, the controls, and the buttons need below the picture.
    public func pictureHeight(in geometry: ScreenGeometry, controlsHeight: CGFloat) -> CGFloat {
        if let foldTop = geometry.foldTop { return foldTop }
        let window = geometry.window.height
        let free = geometry.insets.top + geometry.safeSize.height - controlsHeight
        return min(max(free, window * Self.smallestPicture), window * Self.largestPicture)
    }

    private static let shortWindow: CGFloat = 700
    private static let roomySide: CGFloat = 700
    private static let smallestPicture: CGFloat = 0.22
    private static let largestPicture: CGFloat = 0.39
}

/// Sizes of a scene in a one-column screen.
public enum SceneMetrics {
    public static let shortHeight: CGFloat = 188
    public static let smallestHeight: CGFloat = 140

    /// The width a title leaves free for the subject beside it. It is less than the subject takes, so a title keeps two lines on a narrow phone.
    public static let besideTitle: CGFloat = 112
    public static let behindTitleRoad: CGFloat = 10

    /// Between the last line of the title and the road under it.
    public static let titleToRoad: CGFloat = 4
    static let behindTitleScale: CGFloat = 0.5
    static let behindTitleSubject: CGFloat = 150
    static let behindTitleTrailing: CGFloat = 8
}
