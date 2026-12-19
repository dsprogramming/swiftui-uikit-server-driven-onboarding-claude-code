import SwiftUI

public struct FormField: View {
    /// Keyboard variants a caller can request without depending on a platform input framework.
    public enum Keyboard: Sendable {
        case text
        case decimal
    }

    private let title: String
    private let placeholder: String
    private let text: Binding<String>
    private let keyboard: Keyboard
    private let errorText: String?

    public init(
        title: String,
        placeholder: String,
        text: Binding<String>,
        keyboard: Keyboard = .text,
        errorText: String? = nil
    ) {
        self.title = title
        self.placeholder = placeholder
        self.text = text
        self.keyboard = keyboard
        self.errorText = errorText
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            Text(title)
                .font(.subheadline)
            TextField(placeholder, text: text, axis: .vertical)
                .lineLimit(1...4)
                .textFieldStyle(.plain)
                .font(.body)
                .padding(.horizontal, Spacing.element)
                .padding(.vertical, 10)
                .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary, lineWidth: 1))
                .keyboard(keyboard)
            if let errorText {
                Text(errorText)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }
}

private extension View {
    /// Applies the requested keyboard where the platform has one, and stays inert on platforms that do not.
    @ViewBuilder
    func keyboard(_ keyboard: FormField.Keyboard) -> some View {
        #if os(iOS)
        switch keyboard {
        case .text: self
        case .decimal: self.keyboardType(.decimalPad)
        }
        #else
        self
        #endif
    }
}
