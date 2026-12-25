@testable import CourierData
import CourierDomain
import Foundation
import Testing

/// One file of the examples that every app and the server share; `Scripts/update-specification.sh` copies them here.
struct SpecificationExample: Sendable, CustomTestStringConvertible {
    let name: String
    private let data: Data

    var testDescription: String { name }

    static let flows = load("flows")
    static let plans = load("plans")

    static func flow(_ name: String) throws -> FlowDefinition {
        try #require(flows.first { $0.name == name }).readFlow()
    }

    /// The flow inside the example, exactly as a server would send it.
    func readFlow() throws -> FlowDefinition {
        try FlowReader().read(JSONSerialization.data(withJSONObject: expectedDocument()))
    }

    func expectedDocument() throws -> NSDictionary {
        let example = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        return try #require(example["document"] as? NSDictionary)
    }

    func decode<Value: Decodable>(_ type: Value.Type) throws -> Value {
        try JSONDecoder().decode(type, from: data)
    }

    private static func load(_ folder: String) -> [Self] {
        let files = Bundle.module.urls(forResourcesWithExtension: "json", subdirectory: "Specification/\(folder)") ?? []
        return files.compactMap { file in
            (try? Data(contentsOf: file)).map { Self(name: file.deletingPathExtension().lastPathComponent, data: $0) }
        }.sorted { $0.name < $1.name }
    }
}
