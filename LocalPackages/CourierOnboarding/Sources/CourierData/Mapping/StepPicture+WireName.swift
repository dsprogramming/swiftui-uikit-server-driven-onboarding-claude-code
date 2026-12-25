import CourierDomain

extension StepPicture {
    init?(wireName: String) {
        switch wireName {
        case "welcome": self = .welcome
        case "parcel": self = .parcel
        case "town": self = .town
        case "clock": self = .clock
        case "ready": self = .ready
        default: return nil
        }
    }
}
