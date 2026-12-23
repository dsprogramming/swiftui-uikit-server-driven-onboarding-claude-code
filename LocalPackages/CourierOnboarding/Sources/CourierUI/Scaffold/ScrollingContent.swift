import DesignSystem
import SwiftUI

/// The part of a screen that scrolls when it does not fit, together with the pictures that belong to it.
struct ScrollingContent<Content: View>: View {
    private let plan: ScreenPlan
    private let scene: SceneSubject
    private let keepsEndVisible: Bool
    private let content: Content

    init(plan: ScreenPlan, scene: SceneSubject, keepsEndVisible: Bool, @ViewBuilder content: () -> Content) {
        self.plan = plan
        self.scene = scene
        self.keepsEndVisible = keepsEndVisible
        self.content = content()
    }

    // The horizontal margin sits inside the scroll view rather than around it.
    // A scroll view clips to its bounds, so an outer margin would cut off any glyph that draws past its frame.
    // It also keeps the scroll indicator at the screen edge, where the system places it.
    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(spacing: 0) {
                    if case let .aboveTitle(illustration, height) = plan.picture {
                        IllustrationView(illustration)
                            .frame(height: height)
                    }
                    content
                        .padding(.top, plan.contentTop)
                        .modifier(ContentColumn(plan: plan))
                        .backgroundPreferenceValue(TitleBounds.self) { title in
                            if plan.picture == .behindTitle, let title {
                                SceneBehindTitle(scene: scene, title: title, insets: plan.geometry.insets)
                            }
                        }
                        .id(ScrollTarget.content)
                }
            }
            // Read from the scroll view itself, so the scroll starts only after it has taken its new size.
            .onScrollGeometryChange(for: CGFloat.self) { $0.contentSize.height - $0.containerSize.height } action: { _, overflow in
                guard keepsEndVisible, overflow > 0 else { return }
                scroll.scrollTo(ScrollTarget.content, anchor: .bottom)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .clippedUnderNavigationBar(plan.picture != .behindTitle)
        .frame(maxHeight: plan.contentLimit)
        .overlay(alignment: .bottom) {
            if case let .aboveButtons(illustration, height, bottom) = plan.picture {
                IllustrationView(illustration)
                    .frame(height: height)
                    .padding(.bottom, bottom)
                    .allowsHitTesting(false)
                    .ignoresSafeArea(.container, edges: .horizontal)
            }
        }
    }
}

/// From the top and the sides of the window to the road under the last line of the title.
private struct SceneBehindTitle: View {
    let scene: SceneSubject
    let title: Anchor<CGRect>
    let insets: EdgeInsets

    var body: some View {
        GeometryReader { proxy in
            SceneView(behindTitle: scene)
                .frame(
                    width: insets.leading + proxy.size.width + insets.trailing,
                    height: insets.top + proxy[title].maxY + SceneMetrics.belowTitle
                )
                .offset(x: -insets.leading, y: -insets.top)
        }
    }
}

private enum ScrollTarget {
    case content
}
