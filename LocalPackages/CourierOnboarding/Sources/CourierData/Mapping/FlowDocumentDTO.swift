import CourierDomain
import Foundation

/// Version 2 of the flow, read as tolerantly as the contract asks: a field the app does not know is ignored.
struct FlowDocumentDTO: Decodable {
    static let supportedVersion = 2

    let revision: String
    let language: String
    let steps: [FlowStepDTO]

    init(from decoder: any Decoder) throws {
        let fields = try decoder.container(keyedBy: FlowField.self)
        guard (try? fields.decode(Int.self, forKey: .version)) == Self.supportedVersion else { throw FlowError.unsupportedVersion }
        revision = try fields.matching(/[A-Za-z0-9][A-Za-z0-9._-]{0,63}/, .revision)
        language = try fields.matching(/[a-z]{2,3}(?:-[A-Za-z0-9]{2,8})*/, .language)
        steps = try fields.decode([FlowStepDTO].self, forKey: .steps)
    }
}
