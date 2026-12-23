import DesignSystem
import SwiftUI

/// The layout every step shares: a title, scrolling content, buttons, and a picture where there is room for one.
///
/// `ScreenLayout` decides the arrangement. The content keeps its place in the view tree in all of them,
/// so a window that changes size keeps the scroll position, the text input, and its focus.
struct OnboardingScaffold<Content: View, Footer: View>: View {
    let screen: AccessibilityID.Screen
    let title: String
    let subtitle: String

    /// The picture of a wide screen.
    let scene: SceneSubject

    /// The illustration of a one-column screen. It is the first thing to go when the content needs the space.
    let artwork: ScreenArtwork?
    let density: Density

    /// Puts the scene behind the title of a one-column screen that has no illustration of its own.
    let hasSceneBehindTitle: Bool

    /// Scrolls to the end of the content while it is set, so a message under a focused field is not left behind the keyboard.
    let keepsContentEndVisible: Bool
    let content: Content
    let footer: Footer

    /// How much air a screen keeps around its title and description.
    enum Density {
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

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var geometry = ScreenGeometry()
    @State private var contentHeight = CGFloat.zero
    @State private var buttonsHeight = CGFloat.zero

    init(
        screen: AccessibilityID.Screen,
        title: String,
        subtitle: String,
        scene: SceneSubject,
        artwork: ScreenArtwork? = nil,
        density: Density = .regular,
        hasSceneBehindTitle: Bool = false,
        keepsContentEndVisible: Bool = false,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.screen = screen
        self.title = title
        self.subtitle = subtitle
        self.scene = scene
        self.artwork = artwork
        self.density = density
        self.hasSceneBehindTitle = hasSceneBehindTitle
        self.keepsContentEndVisible = keepsContentEndVisible
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        let isSplit = layout.arrangement == .split
        let arrangement = isSplit ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
        arrangement {
            if isSplit {
                leadingHalf
            } else if let topPicture {
                picture(topPicture)
            }
            controls
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { ColorToken.background.color.ignoresSafeArea() }
        .onGeometryChange(for: ScreenGeometry.self) { ScreenGeometry($0) } action: { geometry = $0 }
        // A top illustration belongs to the screens that start a new stack, which have no Back control to show.
        .navigationBarHidden(when: layout.isColumn && artwork?.isAtTop == true)
    }

    private var layout: ScreenLayout {
        ScreenLayout(
            window: geometry.window,
            isRegularWidth: horizontalSizeClass == .regular,
            usesLargeText: dynamicTypeSize.isAccessibilitySize
        )
    }
}

// MARK: - Title

private extension OnboardingScaffold {
    var header: some View {
        VStack(alignment: .leading, spacing: Spacing.titleToDescription) {
            Text(title)
                .textStyle(titleStyle)
                .foregroundStyle(ColorToken.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(screen.identifier)
                .padding(.trailing, reservesSceneBehindTitle ? SceneMetrics.besideTitle : .zero)
                .frame(maxWidth: reservesSceneBehindTitle ? .infinity : nil, alignment: .leading)
                .padding(.bottom, sceneBelowTitle)
                .background { sceneBehindTitle }
            Text(subtitle)
                .textStyle(layout.descriptionStyle)
                .foregroundStyle(ColorToken.textSecondary)
        }
    }

    var reservesSceneBehindTitle: Bool {
        hasSceneBehindTitle && layout.reservesSceneBehindTitle
    }

    /// Showing the scene leaves the height of the content as it is, so it cannot change the answer.
    var showsSceneBehindTitle: Bool {
        hasSceneBehindTitle && contentHeight > 0
            && layout.showsSceneBehindTitle(controlsHeight: controlsHeight, safeHeight: geometry.safeSize.height)
    }

    /// What the road of the scene takes under the title.
    var sceneBelowTitle: CGFloat {
        showsSceneBehindTitle ? SceneMetrics.titleToRoad + SceneMetrics.behindTitleRoad : .zero
    }

    /// Reaches the top and the sides of the window.
    @ViewBuilder var sceneBehindTitle: some View {
        if showsSceneBehindTitle {
            SceneView(behindTitle: scene)
                .padding(.horizontal, -Spacing.screenEdge)
                .padding(.top, -(titleTop + geometry.insets.top))
        }
    }

    var titleStyle: TextStyle {
        let isShortPhone = layout.arrangement == .shortColumn && layout.titleStyle == .screenTitle
        return isShortPhone && artwork?.placement == .aboveTitle ? .screenTitleSmall : layout.titleStyle
    }

    /// The design measures from the Back control, while content starts below the bar, which since iOS 26 is taller than the control.
    var titleTop: CGFloat {
        guard layout.arrangement != .stacked, topPicture == nil else { return Spacing.titleTop }
        guard let artwork, artwork.isAtTop, layout.isColumn else {
            // The road under the title takes its height from the space above, so the content stays where it was.
            return density.titleTop - NavigationBarMetrics.spaceBelowBack - sceneBelowTitle
        }
        return artwork.placement == .aboveTitle && artworkHeight != nil ? Spacing.illustrationToTitle : density.titleTop
    }

    /// The half that ends at the middle of the window, which is where a phone folds.
    var leadingHalf: some View {
        header
            .padding(.top, titleTop)
            .padding(layout.titleMargins(insets: geometry.insets))
            .frame(
                width: max(0, geometry.window.width / 2 - geometry.insets.leading),
                alignment: .topLeading
            )
            .frame(maxHeight: .infinity, alignment: .top)
            .background { SceneView(scene, showsSun: false).ignoresSafeArea() }
    }
}

// MARK: - Controls

private extension OnboardingScaffold {
    var controls: some View {
        VStack(spacing: Spacing.contentToButtons) {
            scrollingContent
            if pinsButtons {
                measuredButtons
                    .padding(.bottom, layout.buttonsToSafeArea)
            }
        }
    }

    // The horizontal margin sits inside the scroll view rather than around it.
    // A scroll view clips to its bounds, so an outer margin would cut off any glyph that draws past its frame.
    // It also keeps the scroll indicator at the screen edge, where the system places it.
    var scrollingContent: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(spacing: 0) {
                    if let artwork, artwork.placement == .aboveTitle, let artworkHeight {
                        IllustrationView(artwork.illustration)
                            .frame(height: artworkHeight)
                    }
                    textAndContent
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
                        .id(ScrollTarget.content)
                    if !pinsButtons {
                        measuredButtons.padding(.vertical, Spacing.contentToButtonsBesidePicture)
                    }
                }
                // Beside a picture the controls stand in the middle of their half.
                .frame(minHeight: !pinsButtons ? geometry.safeSize.height : nil)
            }
            // Read from the scroll view itself, so the scroll starts only after it has taken its new size.
            .onScrollGeometryChange(for: CGFloat.self) { $0.contentSize.height - $0.containerSize.height } action: { _, overflow in
                guard keepsContentEndVisible, overflow > 0 else { return }
                scroll.scrollTo(ScrollTarget.content, anchor: .bottom)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .clippedUnderNavigationBar(!showsSceneBehindTitle)
        .overlay(alignment: .bottom) {
            if let artwork, !artwork.isAtTop, let artworkHeight {
                IllustrationView(artwork.illustration)
                    .frame(height: artworkHeight)
                    .padding(.bottom, artwork.bottomInset)
                    .frame(height: artwork.placement == .inFreeSpace ? freeHeight : nil)
                    .allowsHitTesting(false)
                    .ignoresSafeArea(.container, edges: .horizontal)
            }
        }
    }

    var textAndContent: some View {
        VStack(alignment: .leading, spacing: density.descriptionToContent) {
            if layout.arrangement != .split {
                header
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, layout.arrangement == .split ? Spacing.contentToButtonsBesidePicture : titleTop)
        .modifier(ContentColumn(layout: layout, insets: geometry.insets))
    }

    var pinsButtons: Bool {
        layout.pinsButtons(contentHeight: contentHeight, buttonsHeight: buttonsHeight, safeHeight: geometry.safeSize.height)
    }

    var measuredButtons: some View {
        buttons
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { buttonsHeight = $0 }
    }

    /// Side by side in a short window, unless the text is too large for half a line.
    var buttons: some View {
        let isSideBySide = layout.arrangement == .shortColumn && dynamicTypeSize <= .large
        let row = isSideBySide
            ? AnyLayout(HStackLayout(spacing: Spacing.betweenButtons))
            : AnyLayout(VStackLayout(spacing: Spacing.betweenButtons))
        return row { footer }
            .modifier(ContentColumn(layout: layout, insets: geometry.insets))
    }
}

// MARK: - Picture

private extension OnboardingScaffold {
    enum TopPicture {
        case scene(height: CGFloat)
        case illustration(Illustration, height: CGFloat)
    }

    /// The picture across the top of the window, with its height measured from the very edge.
    var topPicture: TopPicture? {
        switch layout.arrangement {
        case .split:
            return nil
        case .stacked:
            return .scene(height: layout.pictureHeight(in: geometry, controlsHeight: controlsHeight))
        case .column, .shortColumn:
            guard let artwork, artwork.placement == .underStatusBar else { return nil }
            if let artworkHeight { return .illustration(artwork.illustration, height: artworkHeight) }
            // A picture that would not fit whole gives way to a scene, which fills whatever is left.
            let height = freeHeight + geometry.insets.top
            return height >= SceneMetrics.smallestHeight ? .scene(height: min(height, SceneMetrics.shortHeight)) : nil
        }
    }

    func picture(_ picture: TopPicture) -> some View {
        let height = switch picture {
        case let .scene(height), let .illustration(_, height): height
        }
        // A colour takes the whole width, and the picture over it reaches under the status bar.
        return ColorToken.background.color
            .frame(height: max(0, height - geometry.insets.top))
            .overlay {
                Group {
                    switch picture {
                    case .scene: SceneView(scene, showsSun: true, insets: geometry.insets)
                    case let .illustration(illustration, _): IllustrationView(illustration)
                    }
                }
                .ignoresSafeArea()
            }
    }

    /// The height the illustration of a one-column screen gets, or nothing when it has to go.
    var artworkHeight: CGFloat? {
        guard layout.isColumn, let artwork, geometry.window.width > 0, contentHeight > 0 else { return nil }
        let coveredInset = artwork.placement == .underStatusBar ? geometry.insets.top : 0
        return artwork.height(forWidth: geometry.window.width, freeHeight: freeHeight + coveredInset)
    }

    /// What the text, the content, and the buttons need when nothing scrolls.
    var controlsHeight: CGFloat {
        contentHeight + Spacing.contentToButtons + buttonsHeight + layout.buttonsToSafeArea
    }

    var freeHeight: CGFloat {
        max(0, geometry.safeSize.height - controlsHeight)
    }
}

/// Limits the width of the text and the controls and keeps their margins.
private struct ContentColumn: ViewModifier {
    let layout: ScreenLayout
    let insets: EdgeInsets

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: layout.contentWidth)
            .padding(layout.contentMargins(insets: insets))
            .frame(maxWidth: .infinity)
    }
}

private enum ScrollTarget {
    case content
}
