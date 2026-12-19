import DesignSystem
import SwiftUI

struct OnboardingScaffold<Content: View, Footer: View>: View {
    let screen: AccessibilityID.Screen
    let title: String
    let subtitle: String?
    let content: Content
    let footer: Footer

    init(
        screen: AccessibilityID.Screen,
        title: String,
        subtitle: String? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.screen = screen
        self.title = title
        self.subtitle = subtitle
        self.content = content()
        self.footer = footer()
    }

    // The horizontal margin sits inside the scroll view rather than around it.
    // A scroll view clips to its bounds, so an outer margin would cut off any glyph that draws past its frame,
    // such as the badge of `person.crop.circle.badge.checkmark` at accessibility text sizes.
    // It also keeps the scroll indicator at the screen edge, where the system places it.
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.section) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.section) {
                    VStack(alignment: .leading, spacing: Spacing.element) {
                        Text(title)
                            .font(.largeTitle.bold())
                            .accessibilityIdentifier(screen.identifier)
                        if let subtitle {
                            Text(subtitle)
                                .font(.body)
                                .foregroundStyle(AccessibleColor.secondaryText)
                        }
                    }
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.screenEdge)
            }
            .scrollBounceBehavior(.basedOnSize)
            footer
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Spacing.screenEdge)
        }
        .padding(.vertical, Spacing.screenEdge)
    }
}
