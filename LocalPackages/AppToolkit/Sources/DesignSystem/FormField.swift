import SwiftUI

public struct FormField: View {
    private let title: String
    private let placeholder: String
    private let text: Binding<String>
    private let errorText: String?

    public init(title: String, placeholder: String, text: Binding<String>, errorText: String? = nil) {
        self.title = title
        self.placeholder = placeholder
        self.text = text
        self.errorText = errorText
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            Text(title)
                .font(.subheadline)
            TextField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
            if let errorText {
                Text(errorText)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }
}
