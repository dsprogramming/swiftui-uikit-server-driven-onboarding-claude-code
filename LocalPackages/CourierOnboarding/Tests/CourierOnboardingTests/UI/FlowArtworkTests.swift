import CourierDomain
@testable import CourierUI
import DesignSystem
import Testing

@Suite("Artwork a flow can name")
struct FlowArtworkTests {
    @Test("Every icon has artwork, and a missing one gets a general icon")
    func hasEveryIcon() {
        #expect(Set(Icon.artwork.keys) == Set(StepIcon.allCases))
        #expect(Icon(StepIcon?.none) == .sliders)
    }

    @Test("Without a picture, one column shows nothing and a wide window a general scene")
    func showsAGeneralScene() {
        #expect(ScreenPicture(nil) == ScreenPicture(scene: .parcel(with: []), inColumn: .none))
    }

    @Test("The parcel carries the icons of the selected options, and a car has a scene of its own")
    func showsTheSelection() {
        #expect(ScreenPicture(.parcel, selected: [.bag, .phone]).scene == .parcel(with: [.bag, .phone]))
        #expect(ScreenPicture(.parcel, selected: [.car]).scene == .car)

        let crowded = ScreenPicture(.parcel, selected: Array(repeating: .bag, count: 12))
        #expect(crowded.scene == .parcel(with: Array(repeating: .bag, count: 5)))
    }

    @Test("A keyboard takes the illustration of one column and leaves the scene of a wide window")
    func dropsTheIllustration() {
        #expect(ScreenPicture(.clock).withoutIllustration == ScreenPicture(scene: .clock, inColumn: .none))
        // The title keeps room for a scene behind it, so dropping that one would move the words under the finger.
        #expect(ScreenPicture(.parcel).withoutIllustration == ScreenPicture(.parcel))
    }
}
