import CourierDomain
import DesignSystem

extension ScreenPicture {
    /// The most bubbles that stand over the parcel without touching each other.
    private static let mostBubbles = 5

    /// The version of a picture for a wide window and for one column.
    ///
    /// Without a name, or with one the app does not know, one column shows nothing and a wide window a general scene.
    init(_ picture: StepPicture?, selected icons: [Icon] = []) {
        switch picture {
        case .welcome: self.init(scene: .movingParcel, inColumn: .illustration(.welcome, .underStatusBar))
        // The design draws only the car, so any other choice shows its icon beside the parcel.
        case .parcel where icons == [.car]: self.init(scene: .car, inColumn: .sceneBehindTitle)
        case .parcel: self.init(scene: .parcel(with: Array(icons.prefix(Self.mostBubbles))), inColumn: .sceneBehindTitle)
        case .town: self.init(scene: .town, inColumn: .illustration(.serviceArea, .aboveButtons))
        case .clock: self.init(scene: .clock, inColumn: .illustration(.availability, .inFreeSpace))
        case .ready: self.init(scene: .ready, inColumn: .illustration(.ready, .aboveTitle))
        case nil: self.init(scene: .parcel(with: []))
        }
    }

    /// The same without the illustration of one column, for a keyboard or a card that needs its room.
    var withoutIllustration: Self {
        guard case .illustration = inColumn else { return self }
        return Self(scene: scene)
    }
}
