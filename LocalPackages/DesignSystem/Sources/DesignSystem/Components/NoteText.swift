import SwiftUI

/// Small print under a card.
public struct NoteText: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .textStyle(.note)
            .foregroundStyle(ColorToken.textSecondary)
            .padding(.horizontal, Spacing.noteInset)
    }
}
