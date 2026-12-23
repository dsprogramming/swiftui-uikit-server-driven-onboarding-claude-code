import SwiftUI

/// The space a screen has right now: its window, the insets of each edge, and the fold when it divides the display.
///
/// Every edge keeps its own inset, because a bar may stand on one side of the screen alone.
public struct ScreenGeometry: Equatable, Sendable {
    /// Space inside the safe area, which the keyboard also shrinks.
    public let safeSize: CGSize

    public let insets: EdgeInsets

    /// Distance from the top of the window to a fold that runs across it, while the device is partly folded.
    public let foldTop: CGFloat?

    /// The whole window, which stays the same when the keyboard appears.
    public var window: CGSize {
        CGSize(
            width: safeSize.width + insets.leading + insets.trailing,
            height: safeSize.height + insets.top + insets.bottom
        )
    }

    public init(safeSize: CGSize = .zero, insets: EdgeInsets = EdgeInsets(), foldTop: CGFloat? = nil) {
        self.safeSize = safeSize
        self.insets = insets
        self.foldTop = foldTop
    }

    public init(_ proxy: GeometryProxy) {
        self.init(safeSize: proxy.size, insets: proxy.safeAreaInsets, foldTop: Self.foldTop(in: proxy))
    }

    private static func foldTop(in proxy: GeometryProxy) -> CGFloat? {
        // The API arrived with iOS 27.1, and the project also builds with an older Xcode.
        #if compiler(>=6.4.2)
        if #available(iOS 27.1, macOS 27.1, *) {
            let fold = proxy.reservedRegions(kind: .division).first { $0.isActive && $0.frame.width > $0.frame.height }
            return fold.map { $0.frame.minY + proxy.safeAreaInsets.top }
        }
        #endif
        return nil
    }
}
