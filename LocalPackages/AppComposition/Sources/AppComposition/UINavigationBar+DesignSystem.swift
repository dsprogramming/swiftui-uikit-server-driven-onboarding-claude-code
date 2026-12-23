#if canImport(UIKit)
import DesignSystem
import UIKit

extension UINavigationBar {
    /// Styles the system bar rather than replacing it, so Back keeps its gesture, its menu, and its accessibility.
    func applyDesignSystem() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        if #available(iOS 26, *) {
            // The system already draws Back on a round surface, so only the icon comes from the design.
            let icon = UIImage(named: Icon.back.assetName, in: Icon.bundle, with: nil)
            appearance.setBackIndicatorImage(icon, transitionMaskImage: icon)
        } else {
            let icon = Self.circledBackIcon()
            appearance.setBackIndicatorImage(icon, transitionMaskImage: icon)
        }
        standardAppearance = appearance
        scrollEdgeAppearance = appearance
        compactAppearance = appearance
        tintColor = UIColor(ColorToken.textPrimary.color)
    }

    /// Before iOS 26 the bar draws a bare icon, so the round card surface is part of the image, in both appearances.
    private static func circledBackIcon() -> UIImage {
        let asset = UIImageAsset()
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            asset.register(drawCircledBackIcon(for: traits), with: traits)
        }
        return asset.image(with: .current).withRenderingMode(.alwaysOriginal)
            .withAlignmentRectInsets(UIEdgeInsets(top: 0, left: Self.backIconInset, bottom: 0, right: 0))
    }

    /// The bar insets its back icon further than the screen margin, and this pulls the circle back to it.
    private static let backIconInset: CGFloat = 11

    private static func drawCircledBackIcon(for traits: UITraitCollection) -> UIImage {
        let side = Size.minimumTouchTarget
        let bounds = CGRect(x: 0, y: 0, width: side, height: side)
        return UIGraphicsImageRenderer(bounds: bounds).image { context in
            UIColor(ColorToken.card.color).resolvedColor(with: traits).setFill()
            context.cgContext.fillEllipse(in: bounds)
            let tint = UIColor(ColorToken.textPrimary.color).resolvedColor(with: traits)
            let icon = UIImage(named: Icon.back.assetName, in: Icon.bundle, with: nil)?.withTintColor(tint)
            let iconSize = icon?.size ?? .zero
            icon?.draw(at: CGPoint(x: bounds.midX - iconSize.width / 2, y: bounds.midY - iconSize.height / 2))
        }
        .withRenderingMode(.alwaysOriginal)
    }
}
#endif
