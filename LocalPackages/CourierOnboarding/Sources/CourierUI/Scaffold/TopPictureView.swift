import DesignSystem
import SwiftUI

/// The picture across the top of the window, reaching under the status bar.
struct TopPictureView: View {
    let picture: ScreenPlan.TopPicture
    let scene: SceneSubject

    /// Measured from the very edge of the window.
    let height: CGFloat
    let insets: EdgeInsets

    var body: some View {
        // A colour takes the whole width, and the picture over it reaches under the status bar.
        ColorToken.background.color
            .frame(height: max(0, height - insets.top))
            .overlay {
                Group {
                    switch picture {
                    case .scene: SceneView(scene, showsSun: true, insets: insets)
                    case let .illustration(illustration): IllustrationView(illustration)
                    }
                }
                .ignoresSafeArea()
            }
    }
}
