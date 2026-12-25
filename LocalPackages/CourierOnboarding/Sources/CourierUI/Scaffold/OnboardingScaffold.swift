import DesignSystem
import SwiftUI

/// The layout every step shares: a title, scrolling content, buttons, and a picture where there is room for one.
///
/// It measures the content, `ScreenPlan` decides where everything goes, and the sections draw it.
/// The content keeps its place in the view tree in every arrangement,
/// so a window that changes size keeps the scroll position, the text input, and its focus.
struct OnboardingScaffold<Content: View, Footer: View>: View {
    private let screen: AccessibilityID.Screen
    private let title: String
    private let subtitle: String?
    private let picture: ScreenPicture
    private let density: ScreenDensity
    private let isFirstInStack: Bool
    private let keepsContentEndVisible: Bool
    private let content: Content
    private let footer: Footer

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var heights = ScreenPlan.Heights()

    /// - Parameters:
    ///   - isFirstInStack: The screen has no Back control to show, so one column gives the space of the bar to the picture.
    ///   - keepsContentEndVisible: Scrolls to the end of the content while it is set, so a message under a focused field is not left behind the keyboard.
    init(
        screen: AccessibilityID.Screen,
        title: String,
        subtitle: String?,
        picture: ScreenPicture,
        density: ScreenDensity = .regular,
        isFirstInStack: Bool = false,
        keepsContentEndVisible: Bool = false,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.screen = screen
        self.title = title
        self.subtitle = subtitle
        self.picture = picture
        self.density = density
        self.isFirstInStack = isFirstInStack
        self.keepsContentEndVisible = keepsContentEndVisible
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        // Read here rather than measured into a state, so the very first pass already knows the window.
        GeometryReader { proxy in
            screen(plan(for: ScreenGeometry(proxy)))
        }
        .background { ColorToken.background.color.ignoresSafeArea() }
    }

    private func plan(for geometry: ScreenGeometry) -> ScreenPlan {
        let layout = ScreenLayout(
            window: geometry.window,
            isRegularWidth: horizontalSizeClass == .regular,
            textSize: dynamicTypeSize
        )
        return ScreenPlan(layout: layout, geometry: geometry, picture: picture, density: density, heights: heights)
    }

    private func screen(_ plan: ScreenPlan) -> some View {
        let header = ScreenHeader(screen: screen, title: title, subtitle: subtitle, plan: plan)
        let isSplit = plan.picture == .besideControls
        let arrangement = isSplit ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
        return arrangement {
            if isSplit {
                LeadingHalf(header: header, scene: picture.scene, plan: plan)
            } else if case let .acrossTop(topPicture, height) = plan.picture {
                TopPictureView(picture: topPicture, scene: picture.scene, height: height, insets: plan.geometry.insets)
            }
            VStack(spacing: plan.contentToButtons) {
                ScrollingContent(plan: plan, scene: picture.scene, keepsEndVisible: keepsContentEndVisible) {
                    VStack(alignment: .leading, spacing: density.descriptionToContent) {
                        if !isSplit { header }
                        content
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { heights.content = $0 }
                }
                ScreenButtons(plan: plan) { footer }
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { heights.buttons = $0 }
                    .padding(.bottom, plan.buttonsToSafeArea)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationBarHidden(when: isFirstInStack && plan.layout.isColumn)
    }
}
