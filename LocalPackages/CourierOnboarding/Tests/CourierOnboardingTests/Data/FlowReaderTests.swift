@testable import CourierData
import CourierDomain
import Foundation
import Testing

/// What the shared examples cannot show: they compare step IDs, not the content of a step or text that is not JSON.
@Suite("Flow reader")
struct FlowReaderTests {
    @Test("Every field of a step reaches the domain")
    func readsTheContent() throws {
        let flow = try SpecificationExample.flow("full")

        #expect(flow.language == "en")
        let equipment = try #require(flow.steps.first { $0.id == OnboardingStepID("equipment-car") })
        #expect(equipment.title == "Check your equipment")
        #expect(equipment.text == "Confirm the essentials for your car setup.")
        #expect(equipment.picture == .parcel)
        #expect(equipment.conditions == [ChoiceCondition(step: OnboardingStepID("transport"), isOneOf: [OptionID("car")])])
        #expect(equipment.content == .multiChoice(MultiChoiceContent(
            label: "Equipment",
            icon: .bag,
            options: [
                ChoiceOption(id: OptionID("insulated_delivery_bag"), title: "Insulated delivery bag", icon: .bag),
                ChoiceOption(id: OptionID("phone_mount"), title: "Secure phone mount", icon: .phone),
                ChoiceOption(id: OptionID("vehicle_documents"), title: "Vehicle documents", icon: .document)
            ],
            minimumSelected: 3,
            changeButton: "Change transport"
        )))
        let availability = try #require(flow.steps.first { $0.id == OnboardingStepID("availability") })
        #expect(availability.content == .input(InputContent(
            label: "Availability",
            icon: .clock,
            field: "Hours per week",
            placeholder: "For example, 20",
            unit: "hours / week",
            minimum: 5,
            maximum: 60,
            decimals: 2
        )))
        #expect(flow.summary.estimate?.unit == Estimate.Unit(one: "stop", other: "stops"))
        #expect(flow.summary.completion.picture == .ready)
        #expect(flow.summary.completion.button == "Plan another week")
    }

    @Test("A picture and an icon the app does not have are absent, and the step stays")
    func leavesOutAnUnknownPicture() throws {
        let flow = try read(step: """
        {"id":"a","type":"info","required":true,"title":"A","picture":"moon","params":{"points":[{"title":"P","icon":7}]}}
        """)

        #expect(flow.steps.first?.picture == nil)
        #expect(flow.steps.first?.content == .info(InfoContent(points: [InfoPoint(title: "P")])))
    }

    @Test("Text that is not a JSON object is malformed", arguments: ["", "not json", "[]", "null", "7"])
    func rejectsTextThatIsNoObject(_ text: String) {
        #expect(throws: FlowError.malformed) { try FlowReader().read(Data(text.utf8)) }
    }

    @Test("A step that is not an object, or has null for a value, is malformed", arguments: [
        "null",
        "7",
        #"{"id":"a","type":"info","required":true,"title":"A","text":null}"#,
        #"{"id":"a","type":"info","required":true,"title":"A","params":null}"#,
        #"{"id":"a","type":"info","required":true,"title":"A","when":null}"#,
        #"{"id":"a","type":"info","required":"yes","title":"A"}"#
    ])
    func rejectsAMalformedStep(_ step: String) {
        let id = step.hasPrefix("{") ? OnboardingStepID("a") : nil
        #expect(throws: FlowError.updateRequired(step: id, reason: .malformed)) { try read(step: step) }
    }

    @Test("A number that is not written in the one allowed way is malformed", arguments: [
        "07", "+7", "7.", ".5", "1e2", "7,5", "-7", " 7", ""
    ])
    func rejectsAnotherWayToWriteANumber(_ text: String) {
        #expect(text.flowDecimal == nil)
    }

    private func read(step: String) throws -> FlowDefinition {
        try FlowReader().read(Data("""
        {"version":2,"revision":"test","language":"en","steps":[\(step),
        {"id":"plan","type":"summary","required":true,"title":"Plan","params":{"completion":{"title":"Ready"}}}]}
        """.utf8))
    }
}
