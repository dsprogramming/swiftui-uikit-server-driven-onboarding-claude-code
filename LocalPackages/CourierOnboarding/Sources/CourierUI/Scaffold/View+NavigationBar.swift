import SwiftUI

extension View {
    /// Hides the navigation bar where there is one: the package also builds for macOS, so its tests can run on the host.
    @ViewBuilder
    func navigationBarHidden(when isHidden: Bool) -> some View {
        #if os(iOS)
        toolbar(isHidden ? .hidden : .visible, for: .navigationBar)
        #else
        self
        #endif
    }

    /// Keeps scrolled content from showing through the transparent bar.
    ///
    /// Since iOS 26 the system blurs what passes under Back and the clock. Before that nothing separates them, so the content ends at the bar.
    /// - Parameter isClipped: Off while a picture reaches under the bar on purpose. The view keeps its identity either way.
    @ViewBuilder
    func clippedUnderNavigationBar(_ isClipped: Bool) -> some View {
        if #available(iOS 26, macOS 26, *) {
            self
        } else {
            clipShape(BelowNavigationBar(isClipped: isClipped))
        }
    }
}

private struct BelowNavigationBar: Shape {
    let isClipped: Bool

    func path(in rect: CGRect) -> Path {
        // More than any bar is high.
        let above: CGFloat = isClipped ? 0 : 500
        return Path(CGRect(x: rect.minX, y: rect.minY - above, width: rect.width, height: rect.height + above))
    }
}
