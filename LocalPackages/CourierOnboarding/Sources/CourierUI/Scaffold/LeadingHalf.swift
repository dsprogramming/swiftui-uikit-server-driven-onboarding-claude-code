import DesignSystem
import SwiftUI

/// The title over a scene, on the half that ends at the middle of the window, which is where a phone folds.
struct LeadingHalf: View {
    let header: ScreenHeader
    let scene: SceneSubject
    let plan: ScreenPlan

    var body: some View {
        let insets = plan.geometry.insets
        header
            .padding(.top, plan.titleTop)
            .padding(plan.layout.titleMargins(insets: insets))
            .frame(width: max(0, plan.geometry.window.width / 2 - insets.leading), alignment: .topLeading)
            .frame(maxHeight: .infinity, alignment: .top)
            .background { SceneView(scene, showsSun: false).ignoresSafeArea() }
    }
}
