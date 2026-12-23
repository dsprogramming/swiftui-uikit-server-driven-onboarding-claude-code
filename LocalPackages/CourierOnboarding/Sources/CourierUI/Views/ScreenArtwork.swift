import DesignSystem
import SwiftUI

/// A decorative illustration and the place a one-column screen gives it.
///
/// Wider screens show a `SceneView` instead.
struct ScreenArtwork: Equatable {
    enum Placement {
        /// Edge to edge at the very top, under the status bar, on a screen without a navigation bar.
        case underStatusBar

        /// At the top of the content, below the status bar, on a screen without a navigation bar.
        case aboveTitle

        /// Standing directly above the buttons.
        case aboveButtons

        /// In the middle of the space the content leaves free.
        case inFreeSpace
    }

    let illustration: Illustration
    let placement: Placement

    var isAtTop: Bool {
        placement == .underStatusBar || placement == .aboveTitle
    }

    /// The height the illustration gets beside the content, or nothing when it does not fit.
    func height(forWidth width: CGFloat, freeHeight: CGFloat) -> CGFloat? {
        let height = illustration.height(forWidth: width)
        switch placement {
        case .underStatusBar:
            return freeHeight >= height ? height : nil
        case .aboveTitle:
            // The artwork may shrink a little, because it does not have to reach the edges.
            return freeHeight >= height * Self.smallestScale ? min(height, freeHeight) : nil
        case .aboveButtons:
            let needed = height - illustration.emptyTop(forWidth: width) + bottomInset + Spacing.illustrationClearance
            return freeHeight >= needed ? height : nil
        case .inFreeSpace:
            return freeHeight >= height + 2 * Spacing.illustrationClearance ? height : nil
        }
    }

    /// The scaffold already keeps some distance above its buttons, so only the rest is added here.
    var bottomInset: CGFloat {
        placement == .aboveButtons ? Spacing.illustrationToButtons - Spacing.contentToButtons : 0
    }

    private static let smallestScale = 0.6
}
