@testable import CourierData
import CourierDomain
import Foundation
import Testing

@Suite("Plan senders")
struct PlanSenderTests {
    @Test("The device accepts a finished plan, and refuses one with a question left open")
    func checksThePlanOnTheDevice() async throws {
        let sender = DevicePlanSender(appVersion: "1.0.0")

        #expect(await sender.send(try makePlan([OnboardingStepID("area"): .option(OptionID("city"))])) == .accepted)
        #expect(await sender.send(try makePlan([:])) == .failed)
        #expect(await sender.send(try makePlan([OnboardingStepID("area"): .decimal(1)])) == .failed)
    }

    @Test("Automation answers the first plans in the order it names, and the rest go on")
    func followsTheScript() async throws {
        // Given
        let script = EnvironmentPlanSender.environmentValue([.failed, .rejected(step: "area"), .flowOutOfDate])
        let sender = EnvironmentPlanSender(
            environment: [EnvironmentPlanSender.environmentKey: script],
            fallback: DevicePlanSender(appVersion: "1.0.0")
        )
        let plan = try makePlan([OnboardingStepID("area"): .option(OptionID("city"))])

        // When
        var results: [PlanResult] = []
        for _ in 0..<4 { results.append(await sender.send(plan)) }

        // Then
        #expect(results == [.failed, .rejected(step: OnboardingStepID("area")), .flowOutOfDate, .accepted])
    }

    private func makePlan(_ answers: FlowAnswers) throws -> PlanSubmission {
        let flow = try makeFlow([makeChoice("area", of: ["city", "suburb"]), makeSummary()])
        return PlanSubmission(id: UUID(), flow: flow, answers: answers)
    }
}
