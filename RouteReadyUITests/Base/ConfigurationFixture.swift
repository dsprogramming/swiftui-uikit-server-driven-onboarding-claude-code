import CourierData
import Foundation

/// A flow the suite launches the app with in place of the built-in one.
///
/// Each fixture is a plain JSON file in `Fixtures/`, written exactly as a server would send it, so it travels through the app's real reader and its rules.
/// The app reads it from the launch environment under the key `EnvironmentFlowLoader` owns, which this target links for that reason.
enum ConfigurationFixture: String {
    /// Moves the service area in front of the transport.
    case areaFirst = "flow-area-first"

    /// Declares a version of the contract the app does not support, so the built-in flow takes its place.
    case unsupportedVersion = "flow-unsupported-version"

    /// Caps weekly hours at ten and multiplies them only by two, so an estimate is easy to state.
    case narrowHours = "flow-narrow-hours"

    /// Asks a bicycle for eight items, more than any screen shows at once.
    case longList = "flow-long-list"

    /// Has a required step of a type the app does not know.
    case unknownStep = "flow-unknown-step"

    /// Asks for the area before the equipment, then where to park, but only a scooter or a car in the city center, and has an optional step of an unknown type.
    case newQuestions = "flow-new-questions"

    func contents() throws -> String {
        let bundle = Bundle(for: OnboardingUITestCase.self)
        guard let url = bundle.url(forResource: rawValue, withExtension: "json") else {
            throw MissingFixture(name: rawValue)
        }
        return try String(contentsOf: url, encoding: .utf8)
    }
}

struct MissingFixture: Error, CustomStringConvertible {
    let name: String

    var description: String {
        "The fixture \(name).json is not in the test bundle"
    }
}
