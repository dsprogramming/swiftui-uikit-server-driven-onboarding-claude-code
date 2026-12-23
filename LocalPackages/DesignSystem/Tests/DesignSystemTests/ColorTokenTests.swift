import DesignSystem
import Testing

@Suite("Colour tokens")
struct ColorTokenTests {
    struct Specified: Sendable {
        let token: ColorToken
        let colors: AssetCatalog.Colors

        init(_ token: ColorToken, light: UInt32, dark: UInt32) {
            self.token = token
            colors = AssetCatalog.Colors(light: .init(hex: light), dark: .init(hex: dark))
        }
    }

    /// The colour table of the design specification.
    static let specification: [Specified] = [
        Specified(.background, light: 0xE9F5F3, dark: 0x0D2422),
        Specified(.card, light: 0xFFFFFF, dark: 0x17332F),
        Specified(.selectionBorder, light: 0x0B6E69, dark: 0x7FDCCB),
        Specified(.textPrimary, light: 0x12302E, dark: 0xEAF7F4),
        Specified(.textSecondary, light: 0x456462, dark: 0xA5C2BE),
        Specified(.placeholder, light: 0x5E7977, dark: 0x8FAFAA),
        Specified(.iconBackground, light: 0xFFE3D8, dark: 0x4A2B21),
        Specified(.icon, light: 0xB23A14, dark: 0xFFB59C),
        Specified(.iconBackgroundSelected, light: 0xFF8A66, dark: 0xFF8A66),
        Specified(.iconSelected, light: 0x3A1206, dark: 0x3A1206),
        Specified(.radioBorder, light: 0x7B9694, dark: 0x7F9F9A),
        Specified(.accent, light: 0x0B6E69, dark: 0x7FDCCB),
        Specified(.buttonPrimary, light: 0x0B6E69, dark: 0x7FDCCB),
        Specified(.buttonPrimaryText, light: 0xFFFFFF, dark: 0x0D2422),
        Specified(.buttonDisabled, light: 0xCDDFDC, dark: 0x1F3B37),
        Specified(.buttonDisabledText, light: 0x5F7C79, dark: 0x7F9F9A),
        Specified(.highlight, light: 0x0B6E69, dark: 0x7FDCCB),
        Specified(.highlightText, light: 0xFFFFFF, dark: 0x0D2422),
        Specified(.highlightSecondary, light: 0xD5F0EB, dark: 0x1F4A44),
        Specified(.divider, light: 0xE3EEEC, dark: 0x26463F),
        Specified(.sceneSky, light: 0xCFE9E4, dark: 0x143431),
        Specified(.sceneRoad, light: 0x12302E, dark: 0x06110F),
        Specified(.sceneRoadMarking, light: 0xFFFFFF, dark: 0x7FDCCB),
        Specified(.sceneBubble, light: 0xFFFFFF, dark: 0x256059)
    ]

    /// Text and the surface it is drawn on. Disabled controls are left out, because WCAG 1.4.3 exempts them.
    static let textPairs: [(text: ColorToken, surface: ColorToken)] = [
        (.textPrimary, .background), (.textPrimary, .card),
        (.textSecondary, .background), (.textSecondary, .card),
        (.textPrimary, .sceneSky), (.textSecondary, .sceneSky),
        (.placeholder, .card), (.error, .background),
        (.buttonPrimaryText, .buttonPrimary),
        (.highlightText, .highlight), (.highlightSecondary, .highlight)
    ]

    /// Icons, borders, and marks, together with the surface that has to set them off.
    static let graphicPairs: [(graphic: ColorToken, surface: ColorToken)] = [
        (.icon, .iconBackground), (.iconSelected, .iconBackgroundSelected),
        (.radioBorder, .card), (.selectionBorder, .card),
        (.selectionBorder, .background), (.accent, .card)
    ]

    @Test("Every token matches the specification in light and dark", arguments: specification)
    func matchesSpecification(_ expected: Specified) throws {
        #expect(try AssetCatalog.colors(named: expected.token.rawValue) == expected.colors)
    }

    @Test("Tokens, specification, and catalog name the same colours")
    func coversTheSameNames() throws {
        let tokens = Set(ColorToken.allCases.map(\.rawValue))
        #expect(tokens == Set(Self.specification.map(\.token.rawValue)))
        #expect(tokens == (try AssetCatalog.names(in: "Colors", type: "colorset")))
    }

    @Test("Text keeps a 4.5:1 contrast in both appearances", arguments: textPairs)
    func textContrast(text: ColorToken, surface: ColorToken) throws {
        try expectContrast(of: text, on: surface, atLeast: 4.5)
    }

    @Test("Graphics keep a 3:1 contrast in both appearances", arguments: graphicPairs)
    func graphicContrast(graphic: ColorToken, surface: ColorToken) throws {
        try expectContrast(of: graphic, on: surface, atLeast: 3)
    }

    private func expectContrast(of token: ColorToken, on surface: ColorToken, atLeast minimum: Double) throws {
        let front = try AssetCatalog.colors(named: token.rawValue)
        let back = try AssetCatalog.colors(named: surface.rawValue)
        #expect(front.light.contrast(with: back.light) >= minimum)
        #expect(front.dark.contrast(with: back.dark) >= minimum)
    }
}
