import SwiftUI

/// The single selection indicator for every screen that expresses a choice.
/// Selection has to look identical from one screen to the next, so the symbol and its tint live here rather than in each screen.
public struct SelectionMark: View {
    private let isSelected: Bool

    public init(isSelected: Bool) {
        self.isSelected = isSelected
    }

    public var body: some View {
        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
    }
}
