import SwiftUI

/// Every colour the design names, with its light and dark value in `DesignSystem.xcassets`.
///
/// A token is itself a `ShapeStyle`, so a view writes `.foregroundStyle(ColorToken.textPrimary)` and never sees a raw value.
/// The raw value is the name in the design specification, which is also the name a port of the app uses.
public enum ColorToken: String, CaseIterable, Sendable {
    /// Screen background.
    case background

    /// Cards, the input, and the secondary button.
    case card

    /// Border of a selected card and of the focused input.
    case selectionBorder

    /// Titles, card labels, and values.
    case textPrimary

    /// Descriptions, notes, and row labels.
    case textSecondary

    /// Input placeholder.
    case placeholder

    /// Icon circle and the icon inside it.
    case iconBackground
    case icon

    /// The same pair on a selected card.
    case iconBackgroundSelected
    case iconSelected

    /// Ring of an empty selection mark.
    case radioBorder

    /// Fill of a selection mark and the text cursor.
    case accent

    /// Primary button. Its text colour also draws the check mark.
    case buttonPrimary
    case buttonPrimaryText

    /// Primary button while its action is unavailable.
    case buttonDisabled
    case buttonDisabledText

    /// Capacity card, its number, and its label.
    case highlight
    case highlightText
    case highlightSecondary

    /// Lines between rows.
    case divider

    /// Sky, road, and road marking of a scene. Text over the sky uses `textPrimary` and `textSecondary`.
    case sceneSky
    case sceneRoad
    case sceneRoadMarking

    /// The circle behind an icon that floats over the sky.
    case sceneBubble

    /// Validation messages.
    /// The design has no error colour, so the message borrows the darkest warm tone, which passes the contrast check on the screen background.
    public static let error = ColorToken.icon

    /// For an interface that takes a `Color` rather than a `ShapeStyle`.
    public var color: Color {
        Color("Colors/\(rawValue)", bundle: .module)
    }
}

extension ColorToken: ShapeStyle {
    public func resolve(in environment: EnvironmentValues) -> Color {
        color
    }
}
