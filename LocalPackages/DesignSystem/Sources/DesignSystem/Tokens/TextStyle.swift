import SwiftUI

/// Every text style the design names, set in SF Pro Rounded.
///
/// Sizes are the values at the default text size; `textStyle(_:)` scales them with Dynamic Type.
public enum TextStyle: CaseIterable, Sendable {
    case screenTitle

    /// The title on the completion screen of a short window.
    case screenTitleSmall

    /// The title beside or under a picture on an unfolded phone.
    case screenTitleMedium

    /// The title under a picture on a tablet.
    case screenTitleLarge

    /// The title beside a picture on a tablet.
    case screenTitleExtraLarge
    case description

    /// The description on a tablet.
    case descriptionLarge
    case cardLabel
    case button
    case bigNumber
    case inputValue

    /// Field labels, feature rows, and row values.
    case rowValue
    case rowLabel
    case cardCaption
    case note
    case smallLabel

    public var size: CGFloat {
        switch self {
        case .screenTitle: 34
        case .screenTitleSmall: 30
        case .screenTitleMedium: 36
        case .screenTitleLarge: 44
        case .screenTitleExtraLarge: 46
        case .description: 18
        case .descriptionLarge: 20
        case .cardLabel: 20
        case .button: 19
        case .bigNumber: 38
        case .inputValue: 28
        case .rowValue, .rowLabel: 17
        case .cardCaption: 15
        case .note, .smallLabel: 14
        }
    }

    public var lineHeight: CGFloat {
        switch self {
        case .screenTitle: 40
        case .screenTitleSmall: 36
        case .screenTitleMedium: 42
        case .screenTitleLarge: 52
        case .screenTitleExtraLarge: 54
        case .description: 25
        case .descriptionLarge: 28
        case .cardLabel: 26
        case .button: 24
        case .bigNumber: 48
        case .inputValue: 34
        case .rowValue, .rowLabel: 22
        case .cardCaption: 20
        case .note, .smallLabel: 19
        }
    }

    public var weight: Font.Weight {
        switch self {
        case .screenTitle, .screenTitleSmall, .screenTitleMedium, .screenTitleLarge, .screenTitleExtraLarge: .heavy
        case .bigNumber, .inputValue: .heavy
        case .cardLabel, .button, .rowValue, .smallLabel: .bold
        case .description, .descriptionLarge, .rowLabel, .cardCaption, .note: .regular
        }
    }

    public var tracking: CGFloat {
        switch self {
        case .screenTitle, .screenTitleSmall, .screenTitleMedium, .screenTitleLarge, .screenTitleExtraLarge: -0.4
        case .bigNumber: -0.6
        default: 0
        }
    }

    /// The system style whose Dynamic Type curve this one follows, chosen by size so large titles grow more slowly than body copy.
    var scalingReference: Font.TextStyle {
        switch self {
        case .screenTitle, .screenTitleSmall, .screenTitleMedium, .screenTitleLarge, .screenTitleExtraLarge: .largeTitle
        case .bigNumber: .largeTitle
        case .inputValue: .title
        case .cardLabel, .button: .title3
        case .description, .descriptionLarge, .rowValue, .rowLabel: .body
        case .cardCaption: .subheadline
        case .note, .smallLabel: .footnote
        }
    }
}

public extension View {
    /// Applies the font, weight, tracking, and line height of a design text style, scaled with Dynamic Type.
    func textStyle(_ style: TextStyle) -> some View {
        modifier(TextStyleModifier(style: style))
    }
}

private struct TextStyleModifier: ViewModifier {
    /// Height of one SF Pro Rounded line relative to its point size.
    /// SwiftUI only adds space between lines, so the design's line height is reached by adding the difference.
    private static let naturalLineHeight: CGFloat = 1.193

    private let style: TextStyle

    @ScaledMetric private var size: CGFloat

    init(style: TextStyle) {
        self.style = style
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.scalingReference)
    }

    func body(content: Content) -> some View {
        let lineHeight = style.lineHeight * size / style.size
        let extraSpace = max(0, lineHeight - size * Self.naturalLineHeight)
        content
            .font(.system(size: size, weight: style.weight, design: .rounded))
            .tracking(style.tracking)
            .lineSpacing(extraSpace)
            .padding(.vertical, extraSpace / 2)
    }
}
