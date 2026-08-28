import DesignSystem
import SwiftUI

struct OnboardingScaffold<Content: View, Footer: View>: View {
    let title: String
    let subtitle: String?
    let content: Content
    let footer: Footer

    init(
        title: String,
        subtitle: String? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.section) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.section) {
                    VStack(alignment: .leading, spacing: Spacing.element) {
                        Text(title)
                            .font(.largeTitle.bold())
                        if let subtitle {
                            Text(subtitle)
                                .font(.body)
                                .foregroundStyle(.secondary)
                        }
                    }
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            footer
                .frame(maxWidth: .infinity)
        }
        .padding(Spacing.screenEdge)
    }
}
