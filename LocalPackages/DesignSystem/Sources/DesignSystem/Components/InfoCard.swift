import SwiftUI

/// The plain rounded surface that groups rows or tiles. It has no action of its own.
public struct InfoCard<Content: View>: View {
    private let sidePadding: CGFloat
    private let content: Content

    /// - Parameter sidePadding: Smaller than the default only for content that is centred and needs the width.
    public init(sidePadding: CGFloat = Spacing.infoCard, @ViewBuilder content: () -> Content) {
        self.sidePadding = sidePadding
        self.content = content()
    }

    public var body: some View {
        content
            .padding(.horizontal, sidePadding)
            .padding(.vertical, Spacing.cardRowsVertical)
            .frame(maxWidth: .infinity)
            .background(ColorToken.card, in: RoundedRectangle(cornerRadius: Radius.card))
    }
}
