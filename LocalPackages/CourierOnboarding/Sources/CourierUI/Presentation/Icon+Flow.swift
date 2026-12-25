import CourierDomain
import DesignSystem

extension Icon {
    /// Every row of the design has an icon, so a flow without one, or with a name the app does not know, gets a general one.
    init(_ icon: StepIcon?) {
        self = icon.flatMap { Self.artwork[$0] } ?? .sliders
    }

    static let artwork: [StepIcon: Icon] = [
        .bag: .bag,
        .bicycle: .bicycle,
        .car: .car,
        .city: .city,
        .clock: .clock,
        .document: .document,
        .helmet: .helmet,
        .house: .house,
        .map: .map,
        .mix: .mix,
        .phone: .phone,
        .privacy: .privacy,
        .scooter: .scooter,
        .sliders: .sliders,
        .vest: .vest
    ]
}
