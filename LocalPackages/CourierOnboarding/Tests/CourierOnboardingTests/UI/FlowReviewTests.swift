@testable import CourierData
import CourierDomain
@testable import CourierUI
import DesignSystem
import Foundation
import Testing

@Suite("Review of the answers")
struct FlowReviewTests {
    @Test("Every answered step on the path has a row in the words of the flow")
    func showsTheAnswers() {
        // 20 hours × 2.4 × 0.85 for a bicycle × 1.2 in the city center = 48.96, rounded down once.
        let review = FlowReview(finished(BuiltInFlow.value, with: [
            "transport": .option(OptionID("bicycle")),
            "equipment-bicycle": .options(["insulated_delivery_bag", "phone_mount", "protective_helmet", "reflective_gear"].ids),
            "area": .option(OptionID("city_center")),
            "availability": .decimal(20)
        ]))

        #expect(review.rows.map(\.label) == ["Transport", "Equipment", "Area", "Availability"])
        #expect(review.rows.map(\.value) == ["Bicycle", "4 of 4", "City center", "20 hours / week"])
        #expect(review.rows.map(\.icon) == [.bicycle, .bag, .city, .clock])
        #expect(review.rows.map(\.standsAlone) == [true, false, true, true])
        #expect(review.total == FlowReview.Total(caption: "Estimated weekly capacity", value: "48 stops"))
    }

    @Test("An answer to a step that left the path is not shown")
    func leavesOutAnAnswerOffThePath() throws {
        let flow = try makeFlow([
            makeChoice("transport", of: ["bicycle", "car"]),
            makeChoice("permit", of: ["yes"], when: [only("car", of: "transport")]),
            makeSummary()
        ])
        var progress = finished(flow, with: ["transport": .option(OptionID("car")), "permit": .option(OptionID("yes"))])
        #expect(FlowReview(progress).rows.map(\.label) == ["transport", "permit"])

        progress.rewind(to: 0)
        _ = progress.advance(with: .option(OptionID("bicycle")))

        #expect(FlowReview(progress).rows.map(\.label) == ["transport"])
    }

    @Test("The unit of the estimate is singular for exactly one", arguments: [(5, "1 stop"), (4, "0 stops"), (10, "2 stops")])
    func countsTheUnit(hours: Int, expected: String) throws {
        // Every five hours are one stop.
        let hoursID = OnboardingStepID("hours")
        let content = InputContent(label: "Hours", field: "Hours", unit: "hours", minimum: 1, maximum: 60, decimals: 0)
        let estimate = Estimate(
            caption: "Estimate",
            unit: Estimate.Unit(one: "stop", other: "stops"),
            base: 0.2,
            factors: [Estimate.Factor(step: hoursID)]
        )
        let flow = try makeFlow([
            FlowStep(id: hoursID, title: "Hours", content: .input(content)),
            makeSummary(estimate: estimate)
        ])

        #expect(FlowReview(finished(flow, with: ["hours": .decimal(Decimal(hours))])).total?.value == expected)
    }

    @Test("A flow without an estimate has no total")
    func hasNoTotal() throws {
        #expect(FlowReview(FlowProgress(try makeFlow([makeSummary()]))).total == nil)
    }

    private func finished(_ flow: FlowDefinition, with answers: [String: StepAnswer]) -> FlowProgress {
        var progress = FlowProgress(flow)
        while progress.advance(with: answers[progress.currentStep.id.rawValue]) != nil {}
        return progress
    }
}

private extension [String] {
    var ids: Set<OptionID> { Set(map(OptionID.init)) }
}
