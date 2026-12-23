import DesignSystem
import SwiftUI
import Testing

@Suite("Typography and sizes")
struct LayoutTokenTests {
    struct Specified: Sendable {
        let style: TextStyle
        let size: CGFloat
        let lineHeight: CGFloat
        let weight: Font.Weight
    }

    /// The typography table of the design specification.
    static let typography: [Specified] = [
        Specified(style: .screenTitle, size: 34, lineHeight: 40, weight: .heavy),
        Specified(style: .screenTitleSmall, size: 30, lineHeight: 36, weight: .heavy),
        Specified(style: .screenTitleMedium, size: 36, lineHeight: 42, weight: .heavy),
        Specified(style: .screenTitleLarge, size: 44, lineHeight: 52, weight: .heavy),
        Specified(style: .screenTitleExtraLarge, size: 46, lineHeight: 54, weight: .heavy),
        Specified(style: .descriptionLarge, size: 20, lineHeight: 28, weight: .regular),
        Specified(style: .description, size: 18, lineHeight: 25, weight: .regular),
        Specified(style: .cardLabel, size: 20, lineHeight: 26, weight: .bold),
        Specified(style: .button, size: 19, lineHeight: 24, weight: .bold),
        Specified(style: .bigNumber, size: 38, lineHeight: 48, weight: .heavy),
        Specified(style: .inputValue, size: 28, lineHeight: 34, weight: .heavy),
        Specified(style: .rowValue, size: 17, lineHeight: 22, weight: .bold),
        Specified(style: .rowLabel, size: 17, lineHeight: 22, weight: .regular),
        Specified(style: .cardCaption, size: 15, lineHeight: 20, weight: .regular),
        Specified(style: .note, size: 14, lineHeight: 19, weight: .regular),
        Specified(style: .smallLabel, size: 14, lineHeight: 19, weight: .bold)
    ]

    @Test("Every text style matches the specification", arguments: typography)
    func matchesSpecification(_ expected: Specified) {
        #expect(expected.style.size == expected.size)
        #expect(expected.style.lineHeight == expected.lineHeight)
        #expect(expected.style.weight == expected.weight)
    }

    @Test("The specification covers every text style")
    func coversEveryStyle() {
        #expect(Set(Self.typography.map(\.style)) == Set(TextStyle.allCases))
    }

    @Test(
        "Everything a courier taps is at least 44 points high",
        arguments: [Size.button, Size.selectionCard, Size.minimumTouchTarget]
    )
    func touchTargets(height: CGFloat) {
        #expect(height >= 44)
    }

    @Test("A button is a full capsule at its default height")
    func buttonShape() {
        #expect(Radius.button == Size.button / 2)
    }
}
