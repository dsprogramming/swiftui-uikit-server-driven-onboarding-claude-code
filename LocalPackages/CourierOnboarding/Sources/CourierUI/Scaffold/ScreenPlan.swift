import CoreGraphics
import DesignSystem

/// Where everything on a screen goes, decided in one place from the window and from the size of the content.
///
/// A plan never depends on an earlier plan: the measured heights leave out every distance the plan itself adds.
/// The same window and the same content therefore always give the same screen, whatever was shown before.
struct ScreenPlan: Equatable {
    /// The natural heights of the two parts, without the space around them.
    struct Heights: Equatable {
        /// The title, the description, and the content of the step.
        var content = CGFloat.zero
        var buttons = CGFloat.zero

        var areKnown: Bool { content > 0 && buttons > 0 }
    }

    /// The picture that shows, which is never more than one.
    enum Picture: Equatable {
        case none

        /// The scene on the leading half, with the title over it.
        case besideControls

        /// Across the top, with the height measured from the very edge of the window.
        case acrossTop(TopPicture, height: CGFloat)
        case aboveTitle(Illustration, height: CGFloat)
        case behindTitle

        /// Over the free end of the content, at a distance from its lower edge.
        case aboveButtons(Illustration, height: CGFloat, bottom: CGFloat)
    }

    enum TopPicture: Equatable {
        case scene
        case illustration(Illustration)
    }

    let layout: ScreenLayout
    let geometry: ScreenGeometry
    let picture: Picture

    /// Between the top of the safe area, or the picture above, and the title.
    let titleTop: CGFloat
    let titleStyle: TextStyle

    /// The width the title leaves free for the subject of a scene behind it.
    /// It does not depend on whether the scene fits, because the title would otherwise wrap differently and change the answer.
    let titleTrailing: CGFloat

    /// Whether the buttons stay at the bottom while the content scrolls above them.
    let pinsButtons: Bool

    /// The most height the scrolling content takes. Beside a picture it ends with the content, and the buttons follow.
    let contentLimit: CGFloat?

    init(layout: ScreenLayout, geometry: ScreenGeometry, picture: ScreenPicture, density: ScreenDensity, heights: Heights) {
        self.layout = layout
        self.geometry = geometry
        let space = Space(layout: layout, geometry: geometry, heights: heights)

        // The design measures from the Back control, while content starts below the bar, which since iOS 26 is taller than the control.
        let belowBar = density.titleTop - NavigationBarMetrics.spaceBelowBack
        switch layout.arrangement {
        case .split:
            self.picture = .besideControls
            titleTop = belowBar
        case .stacked:
            titleTop = Spacing.titleTop
            self.picture = .acrossTop(
                .scene,
                height: layout.pictureHeight(in: geometry, controlsHeight: space.needed(titleTop: Spacing.titleTop))
            )
        case .column, .shortColumn:
            switch picture.inColumn {
            case .none:
                self.picture = .none
                titleTop = belowBar
            case .sceneBehindTitle:
                self.picture = layout.reservesSceneBehindTitle && space.free(titleTop: belowBar) >= 0 ? .behindTitle : .none
                titleTop = belowBar
            case let .illustration(illustration, .underStatusBar):
                self.picture = space.acrossTop(illustration)
                titleTop = self.picture == .none ? density.titleTop : Spacing.titleTop
            case let .illustration(illustration, .aboveTitle):
                self.picture = space.aboveTitle(illustration)
                titleTop = self.picture == .none ? density.titleTop : Spacing.illustrationToTitle
            case let .illustration(illustration, .aboveButtons):
                self.picture = space.aboveButtons(illustration, titleTop: belowBar)
                titleTop = belowBar
            case let .illustration(illustration, .inFreeSpace):
                self.picture = space.inFreeSpace(illustration, titleTop: belowBar)
                titleTop = belowBar
            }
        }

        titleStyle = Self.titleStyle(layout: layout, picture: picture)
        titleTrailing = picture.inColumn == .sceneBehindTitle && layout.reservesSceneBehindTitle ? SceneMetrics.besideTitle : .zero

        let contentHeight = Self.contentTop(layout: layout, titleTop: titleTop) + heights.content
        pinsButtons = !heights.areKnown || layout.pinsButtons(
            contentHeight: contentHeight,
            buttonsHeight: heights.buttons,
            safeHeight: geometry.safeSize.height
        )
        contentLimit = pinsButtons ? nil : contentHeight
    }

    /// Above the first thing in the scrolling content. Beside a picture the title is not part of it.
    var contentTop: CGFloat {
        Self.contentTop(layout: layout, titleTop: titleTop)
    }

    var contentToButtons: CGFloat {
        pinsButtons ? Spacing.contentToButtons : Spacing.contentToButtonsBesidePicture
    }

    var buttonsToSafeArea: CGFloat {
        pinsButtons ? layout.buttonsToSafeArea : Spacing.contentToButtonsBesidePicture
    }

    private static func contentTop(layout: ScreenLayout, titleTop: CGFloat) -> CGFloat {
        layout.arrangement == .split ? Spacing.contentToButtonsBesidePicture : titleTop
    }

    /// An illustration above the title of a short phone leaves less room for the words.
    private static func titleStyle(layout: ScreenLayout, picture: ScreenPicture) -> TextStyle {
        guard case .illustration(_, .aboveTitle) = picture.inColumn,
              layout.arrangement == .shortColumn, layout.titleStyle == .screenTitle else { return layout.titleStyle }
        return .screenTitleSmall
    }
}

// MARK: - Space in one column

/// What one column has left, and which illustration fits there.
private struct Space {
    let layout: ScreenLayout
    let geometry: ScreenGeometry
    let heights: ScreenPlan.Heights

    /// The share of its height an illustration above the title keeps at least. It may shrink, because it does not have to reach the edges.
    private static let smallestScale = 0.6

    /// What the text, the content, and the buttons need when nothing scrolls.
    func needed(titleTop: CGFloat) -> CGFloat {
        titleTop + heights.content + Spacing.contentToButtons + heights.buttons + layout.buttonsToSafeArea
    }

    /// Negative when the content has to scroll. Until the heights are known nothing is free, so no picture shows too early.
    func free(titleTop: CGFloat) -> CGFloat {
        heights.areKnown ? geometry.safeSize.height - needed(titleTop: titleTop) : -.infinity
    }

    func acrossTop(_ illustration: Illustration) -> ScreenPlan.Picture {
        let available = free(titleTop: Spacing.titleTop) + geometry.insets.top
        let height = height(of: illustration)
        if available >= height { return .acrossTop(.illustration(illustration), height: height) }
        guard available >= SceneMetrics.smallestHeight else { return .none }
        return .acrossTop(.scene, height: min(available, SceneMetrics.shortHeight))
    }

    func aboveTitle(_ illustration: Illustration) -> ScreenPlan.Picture {
        let available = free(titleTop: Spacing.illustrationToTitle)
        let height = height(of: illustration)
        return available >= height * Self.smallestScale ? .aboveTitle(illustration, height: min(height, available)) : .none
    }

    func aboveButtons(_ illustration: Illustration, titleTop: CGFloat) -> ScreenPlan.Picture {
        // The free space already ends some distance above the buttons, so only the rest is added here.
        let bottom = Spacing.illustrationToButtons - Spacing.contentToButtons
        let height = height(of: illustration)
        let emptyTop = illustration.emptyTop(forWidth: geometry.window.width)
        let fits = free(titleTop: titleTop) >= height - emptyTop + bottom + Spacing.illustrationClearance
        return fits ? .aboveButtons(illustration, height: height, bottom: bottom) : .none
    }

    func inFreeSpace(_ illustration: Illustration, titleTop: CGFloat) -> ScreenPlan.Picture {
        let available = free(titleTop: titleTop)
        let height = height(of: illustration)
        guard available >= height + 2 * Spacing.illustrationClearance else { return .none }
        return .aboveButtons(illustration, height: height, bottom: (available - height) / 2)
    }

    private func height(of illustration: Illustration) -> CGFloat {
        illustration.height(forWidth: geometry.window.width)
    }
}
