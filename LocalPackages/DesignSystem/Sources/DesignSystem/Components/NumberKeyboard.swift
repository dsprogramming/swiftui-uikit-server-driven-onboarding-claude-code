import SwiftUI

#if os(iOS)
extension View {
    /// Shows the keyboard for numbers that keeps the controls around the field in place.
    ///
    /// A tablet shows the number pad in a popover that takes the first tap outside it.
    /// Then the full keyboard slides in and moves the button away from the finger.
    /// The docked keyboard with numbers does neither.
    func numberKeyboard() -> some View {
        modifier(NumberKeyboard())
    }
}

private struct NumberKeyboard: ViewModifier {
    @Environment(\.showsNumberPadInPopover) private var showsNumberPadInPopover

    func body(content: Content) -> some View {
        content.keyboardType(showsNumberPadInPopover ? .numbersAndPunctuation : .decimalPad)
    }
}

/// Reads the idiom from the traits of the screen, because the popover depends on the device and not on the window.
private struct ShowsNumberPadInPopover: UITraitBridgedEnvironmentKey {
    static let defaultValue = false

    static func read(from traitCollection: UITraitCollection) -> Bool {
        traitCollection.userInterfaceIdiom == .pad
    }

    static func write(to mutableTraits: inout any UIMutableTraits, value: Bool) {}
}

private extension EnvironmentValues {
    var showsNumberPadInPopover: Bool {
        self[ShowsNumberPadInPopover.self]
    }
}
#endif
