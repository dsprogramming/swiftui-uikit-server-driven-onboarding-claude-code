import CourierDomain
import Foundation

/// Reads version 2 of the flow: the shape is checked here, and the rules between the steps in `FlowDefinition`.
struct FlowReader {
    func read(_ data: Data) throws(FlowError) -> FlowDefinition {
        let document: FlowDocumentDTO
        do {
            document = try JSONDecoder().decode(FlowDocumentDTO.self, from: data)
        } catch let error as FlowError {
            throw error
        } catch {
            throw .malformed
        }

        // Counted before anything is skipped, because two steps with one ID would share an answer.
        let ids = document.steps.compactMap(\.sentID)
        guard Set(ids).count == ids.count else { throw .duplicateID }

        return try FlowDefinition(revision: document.revision, language: document.language, drafts: document.steps.map(\.draft))
    }
}
