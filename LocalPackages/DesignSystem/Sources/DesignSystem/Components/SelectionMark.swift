import SwiftUI

/// The single selection indicator for every screen that expresses a choice.
/// Selection has to look identical from one screen to the next, so its shape and tint live here rather than in each screen.
struct SelectionMark: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            if isSelected {
                Circle().fill(ColorToken.accent)
                Icon.check.image
                    .resizable()
                    .foregroundStyle(ColorToken.buttonPrimaryText)
            } else {
                Circle().strokeBorder(ColorToken.radioBorder, lineWidth: Size.selectionBorder)
            }
        }
        .frame(width: Size.selectionMark, height: Size.selectionMark)
        .accessibilityHidden(true)
    }
}
