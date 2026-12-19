import DesignSystem
import SwiftUI

public struct OnboardingLoadingView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: Spacing.element) {
            ProgressView()
            Text("Preparing your setup…")
                .foregroundStyle(AccessibleColor.secondaryText)
        }
    }
}
