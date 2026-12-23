import DesignSystem
import SwiftUI

/// Every token, component, and picture of the design system on one sheet.
struct DesignKitSheet: View {
    let scheme: ColorScheme

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 56) {
            VStack(alignment: .leading, spacing: 4) {
                Text("RouteReady design kit").textStyle(.screenTitleExtraLarge).foregroundStyle(ColorToken.textPrimary)
                Text(scheme == .dark ? "Dark appearance" : "Light appearance")
                    .textStyle(.descriptionLarge)
                    .foregroundStyle(ColorToken.textSecondary)
            }
            part("Colours") { colours }
            HStack(alignment: .top, spacing: 64) {
                part("Text styles") { textStyles }.frame(width: 760, alignment: .leading)
                part("Distances, radii, and sizes") { distances }
            }
            part("Icons") { icons }
            part("Components") { components }
            part("Illustrations") { illustrations }
            part("Scenes") { scenes }
        }
        .padding(64)
        .frame(width: 1640, alignment: .leading)
        .background(ColorToken.background)
    }

    private func part(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title).textStyle(.screenTitleSmall).foregroundStyle(ColorToken.textPrimary)
            content()
        }
    }

    private func caption(_ text: String) -> some View {
        Text(text).textStyle(.note).foregroundStyle(ColorToken.textSecondary)
    }

    private func state(_ text: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            content()
            caption(text)
        }
    }

    // MARK: Tokens

    private var colours: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 6), spacing: 20) {
            ForEach(ColorToken.allCases, id: \.self) { token in
                VStack(alignment: .leading, spacing: 6) {
                    RoundedRectangle(cornerRadius: 16).fill(token).frame(height: 72)
                        .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(ColorToken.radioBorder, lineWidth: 1) }
                    Text(token.rawValue).textStyle(.smallLabel).foregroundStyle(ColorToken.textPrimary)
                    caption(hex(token))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func hex(_ token: ColorToken) -> String {
        var environment = EnvironmentValues()
        environment.colorScheme = scheme
        let value = token.color.resolve(in: environment)
        let parts = [value.red, value.green, value.blue].map { String(format: "%02X", Int(($0 * 255).rounded())) }
        return "#" + parts.joined() + (value.opacity < 0.995 ? " \(Int((value.opacity * 100).rounded()))%" : "")
    }

    private var textStyles: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(TextStyle.allCases, id: \.self) { style in
                HStack(alignment: .firstTextBaseline, spacing: 20) {
                    Text(String(describing: style)).textStyle(style).foregroundStyle(ColorToken.textPrimary)
                    Spacer()
                    let weight = style.weight == .heavy ? "heavy" : style.weight == .bold ? "bold" : "regular"
                    caption("\(Int(style.size)) / \(Int(style.lineHeight)) · \(weight)")
                }
            }
        }
    }

    private var distances: some View {
        VStack(alignment: .leading, spacing: 7) {
            ForEach(Self.distances, id: \.0) { name, value in
                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 3).fill(ColorToken.accent).frame(width: value * 2.2, height: 14)
                        .frame(width: 250, alignment: .leading)
                    Text(name).textStyle(.smallLabel).foregroundStyle(ColorToken.textPrimary)
                    Spacer()
                    caption("\(Int(value))")
                }
            }
        }
    }

    private static let distances: [(String, CGFloat)] = [
        ("Spacing.screenEdge", Spacing.screenEdge), ("Spacing.titleTop", Spacing.titleTop),
        ("Spacing.titleToDescription", Spacing.titleToDescription), ("Spacing.descriptionToContent", Spacing.descriptionToContent),
        ("Spacing.betweenCards", Spacing.betweenCards), ("Spacing.betweenSections", Spacing.betweenSections),
        ("Spacing.betweenButtons", Spacing.betweenButtons), ("Spacing.contentToButtons", Spacing.contentToButtons),
        ("Spacing.buttonsToSafeArea", Spacing.buttonsToSafeArea), ("Spacing.besideFold", Spacing.besideFold),
        ("Spacing.iconToLabel", Spacing.iconToLabel), ("Spacing.cardLeading", Spacing.cardLeading),
        ("Spacing.cardTrailing", Spacing.cardTrailing), ("Spacing.infoCard", Spacing.infoCard),
        ("Radius.card", Radius.card), ("Radius.button", Radius.button),
        ("Size.minimumTouchTarget", Size.minimumTouchTarget), ("Size.button", Size.button),
        ("Size.selectionCard", Size.selectionCard), ("Size.highlightCard", Size.highlightCard),
        ("Size.featureRow", Size.featureRow), ("Size.summaryRow", Size.summaryRow), ("Size.selectionMark", Size.selectionMark)
    ]

    private var icons: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 9), spacing: 20) {
            ForEach(Icon.allCases, id: \.self) { icon in
                VStack(spacing: 8) {
                    IconCircle(icon, scale: .large)
                    caption(icon.rawValue)
                }
            }
        }
    }

    // MARK: Components

    private var components: some View {
        HStack(alignment: .top, spacing: 40) {
            VStack(alignment: .leading, spacing: 24) {
                state("PrimaryButton: enabled and disabled") {
                    VStack(spacing: Spacing.betweenButtons) {
                        PrimaryButton(title: "Continue") {}
                        PrimaryButton(title: "Continue", isEnabled: false) {}
                    }
                }
                state("SecondaryButton: enabled and disabled") {
                    VStack(spacing: Spacing.betweenButtons) {
                        SecondaryButton(title: "Change transport") {}
                        SecondaryButton(title: "Change transport", isEnabled: false) {}
                    }
                }
                state("SelectionCard: selected and not selected") {
                    VStack(spacing: Spacing.betweenCards) {
                        SelectionCard(title: "Car", icon: .car, isSelected: true) {}
                        SelectionCard(title: "Bicycle", icon: .bicycle, isSelected: false) {}
                    }
                }
            }
            VStack(alignment: .leading, spacing: 24) {
                state("FormField: empty") {
                    FormField(
                        title: "Hours per week",
                        icon: .clock,
                        placeholder: "For example, 20",
                        text: .constant(""),
                        isFocused: $isFocused
                    )
                }
                state("FormField: filled") {
                    FormField(
                        title: "Hours per week",
                        icon: .clock,
                        placeholder: "For example, 20",
                        text: .constant("24"),
                        isFocused: $isFocused
                    )
                }
                state("FormField: with an error") {
                    FormField(
                        title: "Hours per week",
                        icon: .clock,
                        placeholder: "For example, 20",
                        text: .constant("2"),
                        errorText: "Choose between 5 and 60 hours per week.",
                        isFocused: $isFocused
                    )
                }
                state("NoteText") { NoteText("This planning estimate is not a guarantee.") }
            }
            VStack(alignment: .leading, spacing: 24) {
                state("HighlightCard") {
                    HighlightCard(caption: "Estimated weekly capacity", illustration: .parcel) {
                        Text("48 stops").textStyle(.bigNumber).foregroundStyle(ColorToken.highlightText)
                    }
                }
                state("InfoCard with SummaryRow") {
                    InfoCard {
                        VStack(spacing: 0) {
                            SummaryRow(label: "Transport", value: "Bicycle", icon: .bicycle)
                            SummaryRow(label: "Area", value: "City center", icon: .city, showsDivider: false)
                        }
                    }
                }
                state("InfoCard with FeatureRow") {
                    InfoCard {
                        VStack(spacing: 0) {
                            FeatureRow(title: "No account or personal details required", icon: .privacy)
                            FeatureRow(title: "A practical weekly capacity estimate", icon: .map)
                        }
                    }
                }
                state("InfoCard with IconTile") {
                    InfoCard {
                        HStack(alignment: .top) {
                            IconTile(title: "Bicycle", icon: .bicycle)
                            IconTile(title: "City center", icon: .city)
                            IconTile(title: "20 hours / week", icon: .clock)
                        }
                    }
                }
            }
        }
    }

    // MARK: Pictures

    private var illustrations: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 32), count: 4), spacing: 28) {
            ForEach(Illustration.allCases, id: \.self) { item in
                VStack(spacing: 8) {
                    IllustrationView(item).frame(height: 190)
                    caption("\(item.rawValue) · \(Int(item.size.width)) × \(Int(item.size.height))")
                }
            }
        }
    }

    private var scenes: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 24), count: 3), spacing: 24) {
            ForEach(Self.scenes, id: \.0) { name, subject in
                VStack(spacing: 8) {
                    SceneView(subject, showsSun: true).frame(height: 280).clipShape(RoundedRectangle(cornerRadius: Radius.card))
                    caption(name)
                }
            }
        }
    }

    private static let scenes: [(String, SceneSubject)] = [
        ("movingParcel", .movingParcel), ("car", .car), ("parcel with icons", .parcel(with: [.helmet, .vest, .phone])),
        ("town", .town), ("clock", .clock), ("ready", .ready)
    ]
}
