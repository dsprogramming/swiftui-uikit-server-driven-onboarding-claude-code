@testable import CourierUI
import DesignSystem
import SwiftUI
import Testing

/// Which picture a screen shows, and where its title and buttons go.
@Suite("Screen plan")
struct ScreenPlanTests {
    /// An illustration on a phone 390 points wide, together with the least free height that keeps it.
    struct Case: Sendable, CustomTestStringConvertible {
        let testDescription: String
        let illustration: Illustration
        let placement: ScreenPicture.Placement
        let titleTop: CGFloat
        let needed: CGFloat

        /// The height the illustration gets in exactly that space.
        let shown: CGFloat
    }

    static let cases = [
        // It may shrink to 60% of its 230 points.
        Case(testDescription: "Completion, above the title", illustration: .ready, placement: .aboveTitle,
             titleTop: Spacing.illustrationToTitle, needed: 138, shown: 138),
        // 150 points without the 40 empty ones at its top, with 12 more above the buttons and 16 of clearance.
        Case(testDescription: "Service area, above the buttons", illustration: .serviceArea, placement: .aboveButtons,
             titleTop: belowBar, needed: 138, shown: 150),
        // 190 points and 16 of clearance on both sides.
        Case(testDescription: "Weekly hours, in the free space", illustration: .availability, placement: .inFreeSpace,
             titleTop: belowBar, needed: 222, shown: 190),
        Case(testDescription: "Welcome, under the status bar", illustration: .welcome, placement: .underStatusBar,
             titleTop: Spacing.titleTop, needed: 300, shown: 300)
    ]

    @Test("An illustration shows while it fits and goes one point below that", arguments: cases)
    func showsOnlyWhileItFits(_ sample: Case) throws {
        let picture = ScreenPicture(scene: .town, inColumn: .illustration(sample.illustration, sample.placement))
        let fitting = phonePlan(picture, free: sample.needed, titleTop: sample.titleTop)
        #expect(try abs(#require(illustrationHeight(fitting)) - sample.shown) < 0.01)
        #expect(fitting.titleTop == sample.titleTop)
        #expect(illustrationHeight(phonePlan(picture, free: sample.needed - 1, titleTop: sample.titleTop)) == nil)
    }

    @Test("More free space never makes an illustration larger than its design", arguments: cases)
    func neverGrowsPastTheDesign(_ sample: Case) {
        let picture = ScreenPicture(scene: .town, inColumn: .illustration(sample.illustration, sample.placement))
        let plan = phonePlan(picture, free: 900, titleTop: sample.titleTop)
        #expect(illustrationHeight(plan) == sample.illustration.size.height)
    }

    @Test(
        "A lower scene replaces a top illustration that does not fit whole, down to its least height",
        arguments: [(299, 188), (150, 150), (140, 140), (139, nil)] as [(CGFloat, CGFloat?)]
    )
    func sceneReplacesTopIllustration(free: CGFloat, height: CGFloat?) {
        let picture = ScreenPicture(scene: .movingParcel, inColumn: .illustration(.welcome, .underStatusBar))
        let plan = phonePlan(picture, free: free, titleTop: Spacing.titleTop)
        #expect(plan.picture == height.map { .acrossTop(.scene, height: $0) } ?? .none)
    }

    @Test("A scene stands behind the title until the content has to scroll, and never moves it")
    func sceneBehindTitle() {
        let picture = ScreenPicture(scene: .car, inColumn: .sceneBehindTitle)
        let fitting = phonePlan(picture, free: 0, titleTop: Self.belowBar)
        let scrolling = phonePlan(picture, free: -1, titleTop: Self.belowBar)
        #expect(fitting.picture == .behindTitle)
        #expect(scrolling.picture == .none)
        #expect(fitting.contentTop == scrolling.contentTop)
        #expect(fitting.titleTrailing == scrolling.titleTrailing)
    }

    @Test("Larger text leaves the whole line to the title, without a scene behind it")
    func noSceneBehindLargerTitle() {
        let picture = ScreenPicture(scene: .car, inColumn: .sceneBehindTitle)
        let plan = phonePlan(picture, free: 300, titleTop: Self.belowBar, textSize: .xLarge)
        #expect(plan.picture == .none)
        #expect(plan.titleTrailing == 0)
    }

    @Test("Until the content is measured no picture shows in one column")
    func waitsForTheContent() {
        for inColumn in [.sceneBehindTitle, .illustration(.welcome, .underStatusBar), .illustration(.ready, .aboveTitle)]
            as [ScreenPicture.InColumn] {
            let plan = plan(
                ScreenPicture(scene: .town, inColumn: inColumn),
                window: CGSize(width: 390, height: 844), isRegularWidth: false, heights: ScreenPlan.Heights()
            )
            #expect(plan.picture == .none)
        }
    }

    @Test("A wide window shows the scene whatever one column would show")
    func wideWindowsShowTheScene() {
        for inColumn in [.none, .sceneBehindTitle, .illustration(.ready, .aboveTitle)] as [ScreenPicture.InColumn] {
            let picture = ScreenPicture(scene: .ready, inColumn: inColumn)
            let wide = plan(picture, window: CGSize(width: 1210, height: 834), isRegularWidth: true)
            let tall = plan(picture, window: CGSize(width: 834, height: 1210), isRegularWidth: true)
            #expect(wide.picture == .besideControls)
            guard case .acrossTop(.scene, _) = tall.picture else {
                Issue.record("A tall window shows \(tall.picture)")
                return
            }
        }
    }

    @Test("Beside a picture the buttons follow a short list and stay at the bottom under a long one")
    func buttonsBesideAPicture() {
        let picture = ScreenPicture(scene: .town)
        let window = CGSize(width: 951, height: 600)
        // 24 above the content, 396 of it, 132 of buttons, and 24 on both sides of them.
        let short = plan(picture, window: window, isRegularWidth: true, heights: .init(content: 396, buttons: 132))
        let long = plan(picture, window: window, isRegularWidth: true, heights: .init(content: 397, buttons: 132))
        #expect(short.contentLimit == 420)
        #expect(short.contentToButtons == Spacing.contentToButtonsBesidePicture)
        #expect(long.contentLimit == nil)
        #expect(long.contentToButtons == Spacing.contentToButtons)
    }

    @Test("Only a short phone gives a smaller title to a screen with an illustration above it")
    func smallerTitle() {
        let picture = ScreenPicture(scene: .ready, inColumn: .illustration(.ready, .aboveTitle))
        #expect(plan(picture, window: CGSize(width: 375, height: 667), isRegularWidth: false).titleStyle == .screenTitleSmall)
        #expect(plan(picture, window: CGSize(width: 390, height: 844), isRegularWidth: false).titleStyle == .screenTitle)
    }
}

// MARK: - Helpers

private extension ScreenPlanTests {
    static var belowBar: CGFloat { Spacing.titleTop - NavigationBarMetrics.spaceBelowBack }

    /// A tall phone with exactly this much height left after the title, the content, the buttons, and the space around them.
    func phonePlan(_ picture: ScreenPicture, free: CGFloat, titleTop: CGFloat, textSize: DynamicTypeSize = .large) -> ScreenPlan {
        let window = CGSize(width: 390, height: 1200)
        let buttons: CGFloat = 60
        let around = titleTop + Spacing.contentToButtons + Spacing.buttonsToSafeArea
        let heights = ScreenPlan.Heights(content: window.height - free - buttons - around, buttons: buttons)
        return plan(picture, window: window, isRegularWidth: false, textSize: textSize, heights: heights)
    }

    func plan(
        _ picture: ScreenPicture,
        window: CGSize,
        isRegularWidth: Bool,
        textSize: DynamicTypeSize = .large,
        heights: ScreenPlan.Heights = .init(content: 300, buttons: 60)
    ) -> ScreenPlan {
        ScreenPlan(
            layout: ScreenLayout(window: window, isRegularWidth: isRegularWidth, textSize: textSize),
            geometry: ScreenGeometry(safeSize: window),
            picture: picture,
            density: .regular,
            heights: heights
        )
    }

    func illustrationHeight(_ plan: ScreenPlan) -> CGFloat? {
        switch plan.picture {
        case let .acrossTop(.illustration, height), let .aboveTitle(_, height), let .aboveButtons(_, height, _): height
        case .none, .besideControls, .behindTitle, .acrossTop(.scene, _): nil
        }
    }
}
