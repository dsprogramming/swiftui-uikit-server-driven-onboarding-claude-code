import SwiftUI

/// Says what has to be corrected, next to it, and reads it aloud, because it appears after a tap somewhere else.
public struct ErrorText: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .textStyle(.cardCaption)
            .foregroundStyle(ColorToken.error)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Spacing.noteInset)
            .onChange(of: text, initial: true) {
                AccessibilityNotification.Announcement(text).post()
            }
    }
}
