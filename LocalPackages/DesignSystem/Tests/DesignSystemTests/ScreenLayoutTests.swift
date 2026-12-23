@testable import DesignSystem
import SwiftUI
import Testing

@Suite("Screen layout")
struct ScreenLayoutTests {
    struct Window: Sendable, CustomTestStringConvertible {
        let testDescription: String
        let size: CGSize
        let isRegularWidth: Bool
        let arrangement: ScreenLayout.Arrangement
        let titleSize: CGFloat

        init(_ name: String, _ width: CGFloat, _ height: CGFloat, _ arrangement: ScreenLayout.Arrangement, titleSize: CGFloat) {
            testDescription = name
            size = CGSize(width: width, height: height)
            isRegularWidth = arrangement == .split || arrangement == .stacked
            self.arrangement = arrangement
            self.titleSize = titleSize
        }
    }

    static let windows = [
        Window("Phone", 390, 844, .column, titleSize: 34),
        Window("Small phone", 375, 667, .shortColumn, titleSize: 34),
        Window("Folded phone", 466, 678, .shortColumn, titleSize: 34),
        Window("Unfolded phone", 951, 669, .split, titleSize: 36),
        Window("Unfolded phone, upright", 669, 951, .stacked, titleSize: 36),
        Window("Tablet", 1210, 834, .split, titleSize: 46),
        Window("Tablet, upright", 834, 1210, .stacked, titleSize: 44)
    ]

    @Test("The window decides the arrangement and the title size", arguments: windows)
    func arrangement(_ window: Window) {
        let layout = ScreenLayout(window: window.size, isRegularWidth: window.isRegularWidth, textSize: .large)
        #expect(layout.arrangement == window.arrangement)
        #expect(layout.titleStyle.size == window.titleSize)
    }

    @Test("Accessibility text sizes get one column and keep the title size of the window", arguments: windows)
    func largeText(_ window: Window) {
        let layout = ScreenLayout(window: window.size, isRegularWidth: window.isRegularWidth, textSize: .accessibility1)
        #expect(layout.isColumn)
        #expect(layout.titleStyle.size == window.titleSize)
    }

    @Test("The picture takes the free height within its limits", arguments: [(100, 390), (700, 300), (950, 220)] as [(CGFloat, CGFloat)])
    func pictureHeight(controls: CGFloat, expected: CGFloat) {
        let layout = ScreenLayout(window: CGSize(width: 800, height: 1000), isRegularWidth: true, textSize: .large)
        let geometry = ScreenGeometry(
            safeSize: CGSize(width: 800, height: 940),
            insets: EdgeInsets(top: 60, leading: 0, bottom: 0, trailing: 0)
        )
        #expect(abs(layout.pictureHeight(in: geometry, controlsHeight: controls) - expected) < 0.01)
    }

    @Test("The picture ends at the fold")
    func pictureEndsAtTheFold() {
        let layout = ScreenLayout(window: CGSize(width: 669, height: 951), isRegularWidth: true, textSize: .large)
        let geometry = ScreenGeometry(safeSize: CGSize(width: 669, height: 951), foldTop: 460)
        #expect(layout.pictureHeight(in: geometry, controlsHeight: 800) == 460)
    }

    // 420 points of content, 132 of buttons, and 24 on both sides of the buttons fill 600 exactly.
    @Test(
        "Beside a picture the buttons follow the content until the two no longer fit",
        arguments: [(200, false), (420, false), (421, true), (900, true)] as [(CGFloat, Bool)]
    )
    func buttonsBesideAPicture(contentHeight: CGFloat, isPinned: Bool) {
        let layout = ScreenLayout(window: CGSize(width: 951, height: 669), isRegularWidth: true, textSize: .large)
        #expect(layout.pinsButtons(contentHeight: contentHeight, buttonsHeight: 132, safeHeight: 600) == isPinned)
    }

    @Test("In every other arrangement the buttons stay at the bottom", arguments: windows.filter { $0.arrangement != .split })
    func buttonsStayAtTheBottom(_ window: Window) {
        let layout = ScreenLayout(window: window.size, isRegularWidth: window.isRegularWidth, textSize: .large)
        #expect(layout.pinsButtons(contentHeight: 100, buttonsHeight: 132, safeHeight: 600))
    }

    @Test("Two buttons share a line only in a short window", arguments: windows)
    func buttonsSideBySide(_ window: Window) {
        let layout = ScreenLayout(window: window.size, isRegularWidth: window.isRegularWidth, textSize: .large)
        #expect(layout.putsButtonsSideBySide == (window.arrangement == .shortColumn))
    }

    @Test("A scene stands behind the title of a tall phone only", arguments: windows)
    func sceneBehindTitle(_ window: Window) {
        let layout = ScreenLayout(window: window.size, isRegularWidth: window.isRegularWidth, textSize: .large)
        #expect(layout.reservesSceneBehindTitle == (window.arrangement == .column))
    }

    @Test("Text above the default size takes the room of the scene and a whole line for each button", arguments: windows)
    func largerText(_ window: Window) {
        let layout = ScreenLayout(window: window.size, isRegularWidth: window.isRegularWidth, textSize: .xLarge)
        #expect(!layout.reservesSceneBehindTitle)
        #expect(!layout.putsButtonsSideBySide)
        #expect(layout.arrangement == window.arrangement)
    }

    @Test("The keyboard shrinks the safe area and leaves the window as it was")
    func keyboardKeepsTheWindow() {
        let open = ScreenGeometry(
            safeSize: CGSize(width: 390, height: 763),
            insets: EdgeInsets(top: 47, leading: 0, bottom: 34, trailing: 0)
        )
        let typing = ScreenGeometry(
            safeSize: CGSize(width: 390, height: 461),
            insets: EdgeInsets(top: 47, leading: 0, bottom: 336, trailing: 0)
        )
        #expect(open.window == typing.window)
    }

    @Test("A bar on one side replaces the margin of that side alone")
    func oneSidedInset() {
        let layout = ScreenLayout(window: CGSize(width: 466, height: 678), isRegularWidth: false, textSize: .large)
        let margins = layout.contentMargins(insets: EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 84))
        #expect(margins.leading == 24)
        #expect(margins.trailing == 0)
    }

    @Test("Bubbles spread evenly over the parcel", arguments: 1...4)
    func bubblesAreSymmetric(count: Int) {
        let angles = (0..<count).map { SceneView.bubbleAngle(index: $0, count: count) }
        let average: CGFloat = angles.reduce(0, +) / CGFloat(count)
        let deviation: CGFloat = abs(average - CGFloat.pi / 2)
        #expect(deviation < 0.001)
    }
}
