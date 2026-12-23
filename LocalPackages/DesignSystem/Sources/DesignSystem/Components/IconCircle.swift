import SwiftUI

/// A tinted icon on a round background. It repeats what the text beside it says, so VoiceOver skips it.
public struct IconCircle: View {
    public enum Scale: CaseIterable, Sendable {
        /// Selection cards and the input.
        case large

        /// Feature rows and tiles.
        case medium

        /// Summary rows.
        case small

        public var diameter: CGFloat {
            switch self {
            case .large: 60
            case .medium: 44
            case .small: 34
            }
        }

        public var iconSize: CGFloat {
            switch self {
            case .large: 34
            case .medium: 26
            case .small: 21
            }
        }
    }

    private let icon: Icon
    private let scale: Scale
    private let isSelected: Bool

    public init(_ icon: Icon, scale: Scale, isSelected: Bool = false) {
        self.icon = icon
        self.scale = scale
        self.isSelected = isSelected
    }

    public var body: some View {
        icon.image
            .resizable()
            .frame(width: scale.iconSize, height: scale.iconSize)
            .foregroundStyle(isSelected ? ColorToken.iconSelected : ColorToken.icon)
            .frame(width: scale.diameter, height: scale.diameter)
            .background(isSelected ? ColorToken.iconBackgroundSelected : ColorToken.iconBackground, in: Circle())
            .accessibilityHidden(true)
    }
}
