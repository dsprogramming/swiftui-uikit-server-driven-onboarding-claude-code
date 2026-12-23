import SwiftUI

/// The one card that stands out: a caption, a large value, and an illustration in the corner when there is room for it.
///
/// The value arrives as a view so its owner can attach an accessibility identifier to the text itself.
public struct HighlightCard<Value: View>: View {
    private let caption: String
    private let illustration: Illustration
    private let value: Value

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(caption: String, illustration: Illustration, @ViewBuilder value: () -> Value) {
        self.caption = caption
        self.illustration = illustration
        self.value = value()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(caption)
                .textStyle(.cardCaption)
                .foregroundStyle(ColorToken.highlightSecondary)
            value
                .textStyle(.bigNumber)
                .foregroundStyle(ColorToken.highlightText)
        }
        .padding(.horizontal, Spacing.highlightCard)
        .padding(.vertical, Spacing.cardRowsVertical)
        .frame(maxWidth: .infinity, minHeight: Size.highlightCard, alignment: .leading)
        .background(alignment: .bottomTrailing) {
            if dynamicTypeSize <= .large {
                // The artwork stands on the card's lower edge, so the empty strip under its wheels is cut off.
                IllustrationView(illustration)
                    .padding(.trailing, Spacing.betweenCards)
                    .offset(y: illustration.size.height * Self.emptyStrip)
            }
        }
        .background(ColorToken.highlight)
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
    }

    /// Share of the parcel artwork's height that is empty below its wheels.
    private static var emptyStrip: CGFloat { 0.09 }
}
