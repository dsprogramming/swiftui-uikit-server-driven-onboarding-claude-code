import DesignSystem
import SwiftUI

public struct OnboardingLoadingView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: Spacing.betweenSections) {
            ProgressView()
                .tint(ColorToken.accent.color)
            Text("Preparing your setup…")
                .textStyle(.description)
                .foregroundStyle(ColorToken.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ColorToken.background)
        .navigationBarHidden(when: true)
    }
}
