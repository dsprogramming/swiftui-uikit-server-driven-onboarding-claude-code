import SwiftUI

extension View {
    /// The rounded surface shared by selection cards and the input, with the border that marks a selected or focused one.
    ///
    /// The border keeps its space while it is invisible, so selecting a card never moves its content.
    func outlinedCard(isHighlighted: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card)
        return padding(Size.selectionBorder)
            .frame(maxWidth: .infinity, minHeight: Size.selectionCard)
            .background(ColorToken.card, in: shape)
            .overlay {
                if isHighlighted {
                    shape.strokeBorder(ColorToken.selectionBorder, lineWidth: Size.selectionBorder)
                }
            }
    }
}
