import CourierUI
import XCTest

/// Where everything on the screen was at one moment, read from the app in one request.
///
/// Every property of an `XCUIElement` is a separate request to the app, so asking a dozen of them to place one row made the lookups cost more than the taps.
/// A reading does not follow the screen: take a new one after anything that moves the content.
struct ScreenReading {
    private(set) var window: CGRect = .zero

    /// The actions this step offers, from top to bottom.
    private(set) var actionFrames: [CGRect] = []

    private(set) var optionFrames: [String: CGRect] = [:]

    private var scrollView: CGRect?
    private var navigationBar: CGRect?

    /// An empty screen, where nothing is visible.
    init() {}

    @MainActor
    init(of app: XCUIApplication) throws {
        let root = try app.snapshot()
        window = root.frame
        var actions: [String: CGRect] = [:]
        var waiting: [any XCUIElementSnapshot] = [root]
        while let element = waiting.popLast() {
            switch element.elementType {
            case .scrollView: scrollView = scrollView ?? element.frame
            case .navigationBar: navigationBar = navigationBar ?? element.frame
            case .button where element.identifier.hasPrefix(AccessibilityID.optionPrefix):
                optionFrames[element.identifier] = element.frame
            case .button: actions[element.identifier] = element.frame
            default: break
            }
            // Reversed, so the first child is the next one out and the order is the one `firstMatch` follows.
            waiting.append(contentsOf: element.children.reversed())
        }
        actionFrames = [AccessibilityID.primaryAction, AccessibilityID.secondaryAction].compactMap { actions[$0] }
    }

    /// The scroll view without the part under the navigation bar.
    var scrollingArea: CGRect {
        let area = scrollView ?? .zero
        guard let bar = navigationBar, bar.maxY > area.minY else { return area }
        return CGRect(x: area.minX, y: bar.maxY, width: area.width, height: area.maxY - bar.maxY)
    }

    /// Whether the whole frame is inside the part of the screen that scrolls, and not cut by its edge.
    ///
    /// Elements outside the scrolling content, such as a pinned button, are never cut.
    func isWhollyVisible(_ frame: CGRect) -> Bool {
        guard !actionFrames.contains(frame) else { return true }
        // Half a point absorbs rounding.
        return frame.minY >= scrollingArea.minY - 0.5 && frame.maxY <= scrollingArea.maxY + 0.5
    }
}
