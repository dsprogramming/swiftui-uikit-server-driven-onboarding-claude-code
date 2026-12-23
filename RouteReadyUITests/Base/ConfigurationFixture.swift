import CourierData
import Foundation

/// A configuration section the suite launches the app with in place of the bundled one.
///
/// Each fixture is a plain JSON file in `Fixtures/`, written exactly as a server would send it, so it travels
/// through the app's real decoding, mapping, validation, and fallback. The app reads it from the launch
/// environment under the key `EnvironmentOverrideResourceLoader` owns, which this target links for that reason.
enum ConfigurationFixture: String {
    /// Moves the service-area step in front of transport, which the flow contract allows.
    case areaFirstFlow = "flow-area-first"

    /// Declares a contract version the client does not support, so the whole definition falls back to the built-in one.
    case unsupportedFlowVersion = "flow-unsupported-version"

    /// Caps weekly hours at ten and sets every coefficient to one, so an estimate is easy to state.
    case narrowWeeklyHours = "config-narrow-hours"

    /// Requires every equipment item the app knows for a bicycle, which is the longest list a server can send.
    case longList = "config-long-list"

    var resource: OnboardingResource {
        switch self {
        case .areaFirstFlow, .unsupportedFlowVersion: .flow
        case .narrowWeeklyHours, .longList: .config
        }
    }

    var environmentKey: String {
        EnvironmentOverrideResourceLoader.environmentKey(for: resource)
    }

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
