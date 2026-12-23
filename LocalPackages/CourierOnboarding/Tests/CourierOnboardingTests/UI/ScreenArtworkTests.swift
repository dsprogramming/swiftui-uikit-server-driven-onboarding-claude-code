import CoreGraphics
@testable import CourierUI
import DesignSystem
import Testing

/// When a one-column screen shows its illustration, and when the illustration makes room for the content.
@Suite("Screen artwork")
struct ScreenArtworkTests {
    struct Case: Sendable, CustomTestStringConvertible {
        let testDescription: String
        let artwork: ScreenArtwork

        /// The least free height that keeps the illustration on a screen 390 points wide.
        let needed: CGFloat

        /// The height the illustration gets in exactly that space.
        let shown: CGFloat

        init(_ name: String, _ illustration: Illustration, _ placement: ScreenArtwork.Placement, needed: CGFloat, shown: CGFloat) {
            testDescription = name
            artwork = ScreenArtwork(illustration: illustration, placement: placement)
            self.needed = needed
            self.shown = shown
        }
    }

    static let cases = [
        Case("Welcome, under the status bar", .welcome, .underStatusBar, needed: 300, shown: 300),
        // It may shrink to 60% of its 230 points.
        Case("Completion, above the title", .ready, .aboveTitle, needed: 138, shown: 138),
        // 150 points without the 40 empty ones at its top, with 12 more above the buttons and 16 of clearance.
        Case("Service area, above the buttons", .serviceArea, .aboveButtons, needed: 138, shown: 150),
        // 190 points and 16 of clearance on both sides.
        Case("Weekly hours, in the free space", .availability, .inFreeSpace, needed: 222, shown: 190)
    ]

    @Test("An illustration shows while it fits and goes one point below that", arguments: cases)
    func showsOnlyWhileItFits(_ sample: Case) throws {
        let height = try #require(sample.artwork.height(forWidth: 390, freeHeight: sample.needed))
        #expect(abs(height - sample.shown) < 0.01)
        #expect(sample.artwork.height(forWidth: 390, freeHeight: sample.needed - 1) == nil)
    }

    @Test("More free space never makes an illustration larger than its design", arguments: cases)
    func neverGrowsPastTheDesign(_ sample: Case) throws {
        let height = try #require(sample.artwork.height(forWidth: 390, freeHeight: 2000))
        #expect(height == sample.artwork.illustration.size.height)
    }
}
