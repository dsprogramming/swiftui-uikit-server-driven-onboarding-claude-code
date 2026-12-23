import SwiftUI

/// A labelled input on the same surface as a selection card.
/// The caller owns the focus, because a screen may need to react when the keyboard opens.
public struct FormField: View {
    /// Keyboard variants a caller can request without depending on a platform input framework.
    public enum Keyboard: Sendable {
        case text
        case decimal
    }

    private let title: String
    private let icon: Icon
    private let placeholder: String
    private let text: Binding<String>
    private let keyboard: Keyboard
    private let errorText: String?
    private let isFocused: FocusState<Bool>.Binding

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(
        title: String,
        icon: Icon,
        placeholder: String,
        text: Binding<String>,
        keyboard: Keyboard = .text,
        errorText: String? = nil,
        isFocused: FocusState<Bool>.Binding
    ) {
        self.title = title
        self.icon = icon
        self.placeholder = placeholder
        self.text = text
        self.keyboard = keyboard
        self.errorText = errorText
        self.isFocused = isFocused
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.labelToField) {
            Text(title)
                .textStyle(.rowValue)
                .foregroundStyle(ColorToken.textPrimary)
                .accessibilityHidden(true)
            HStack(spacing: Spacing.iconToLabel) {
                if !dynamicTypeSize.isAccessibilitySize {
                    IconCircle(icon, scale: .large, isSelected: isFocused.wrappedValue)
                }
                TextField(title, text: singleLineText, prompt: Text(verbatim: ""), axis: .vertical)
                    .lineLimit(1...4)
                    .textFieldStyle(.plain)
                    .textStyle(.inputValue)
                    .foregroundStyle(ColorToken.textPrimary)
                    .tint(ColorToken.accent.color)
                    .keyboard(keyboard)
                    .focused(isFocused)
                    .accessibilityLabel(title)
                    .accessibilityHint(placeholder)
                    .background(alignment: .leading) {
                        // Drawn here because the design sets it smaller than the value, and a prompt shares the field's font.
                        if text.wrappedValue.isEmpty {
                            Text(placeholder)
                                .textStyle(.description)
                                .foregroundStyle(ColorToken.placeholder)
                                .accessibilityHidden(true)
                        }
                    }
            }
            .padding(.leading, Spacing.cardLeading)
            .padding(.trailing, Spacing.cardTrailing)
            .padding(.vertical, Spacing.cardRowsVertical)
            .outlinedCard(isHighlighted: isFocused.wrappedValue)
            .onTapGesture { isFocused.wrappedValue = true }
            if let errorText {
                Text(errorText)
                    .textStyle(.cardCaption)
                    .foregroundStyle(ColorToken.error)
                    .padding(.horizontal, Spacing.noteInset)
            }
        }
    }

    /// The field wraps large text over several lines, so Return would add a line. It ends the input instead.
    private var singleLineText: Binding<String> {
        Binding(
            get: { text.wrappedValue },
            set: { newValue in
                guard newValue.contains(where: \.isNewline) else {
                    text.wrappedValue = newValue
                    return
                }
                text.wrappedValue = newValue.filter { !$0.isNewline }
                isFocused.wrappedValue = false
            }
        )
    }
}

private extension View {
    /// Applies the requested keyboard where the platform has one, and stays inert on platforms that do not.
    @ViewBuilder
    func keyboard(_ keyboard: FormField.Keyboard) -> some View {
        #if os(iOS)
        switch keyboard {
        case .text: self
        case .decimal: numberKeyboard()
        }
        #else
        self
        #endif
    }
}
