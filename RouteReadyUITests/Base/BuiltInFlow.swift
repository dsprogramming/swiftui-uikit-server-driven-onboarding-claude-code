import CourierUI

/// The steps of the built-in flow, which every fixture keeps.
extension AccessibilityID.Screen {
    static let welcome = step("welcome")
    static let transport = step("transport")
    static let area = step("area")
    static let hours = step("availability")
    static let plan = step("plan")
}

/// The position of an option in the built-in flow, so a scenario names what it picks.
///
/// Rows are addressed by position because the flow decides which options exist and in what order.
/// Every fixture in `Fixtures/` keeps the order.
enum Transport: Int {
    case bicycle, scooter, car

    /// Every transport has an equipment step of its own.
    var equipment: AccessibilityID.Screen { .step("equipment-\(self)") }
}

enum Area: Int {
    case cityCenter, residential, mixed
}
