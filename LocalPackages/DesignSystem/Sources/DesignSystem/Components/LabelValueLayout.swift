import SwiftUI

/// Places a label and its value at the two ends of one line, or one under the other when they do not fit.
///
/// One layout moves the same two views, unlike `ViewThatFits`, which swaps them for others
/// and so makes the accessibility audit report text that does not follow Dynamic Type.
struct LabelValueLayout: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let ideal = subviews.map { $0.sizeThatFits(.unspecified) }
        let lineWidth = ideal.map(\.width).reduce(0, +) + spacing
        let width = proposal.width ?? lineWidth
        if lineWidth <= width {
            return CGSize(width: width, height: ideal.map(\.height).max() ?? 0)
        }
        return CGSize(width: width, height: stackedSizes(of: subviews, width: width).map(\.height).reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        guard let label = subviews.first, let value = subviews.last else { return }
        let lineWidth = subviews.map { $0.sizeThatFits(.unspecified).width }.reduce(0, +) + spacing
        if lineWidth <= bounds.width {
            label.place(at: CGPoint(x: bounds.minX, y: bounds.midY), anchor: .leading, proposal: .unspecified)
            value.place(at: CGPoint(x: bounds.maxX, y: bounds.midY), anchor: .trailing, proposal: .unspecified)
            return
        }
        var origin = bounds.origin
        for (subview, size) in zip(subviews, stackedSizes(of: subviews, width: bounds.width)) {
            subview.place(at: origin, proposal: ProposedViewSize(width: bounds.width, height: nil))
            origin.y += size.height
        }
    }

    private func stackedSizes(of subviews: Subviews, width: CGFloat) -> [CGSize] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
    }
}
