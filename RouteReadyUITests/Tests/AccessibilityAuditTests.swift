import CourierUI
import XCTest

/// Runs XCUITest's accessibility audit on every screen of the flow.
///
/// The large-text walkthrough proves that controls stay reachable; this scenario asks the system's
/// audit for the accessibility problems that layout alone does not show.
final class AccessibilityAuditTests: OnboardingUITestCase {
    func testEveryScreenPassesTheAccessibilityAudit() throws {
        answerThePlans(with: .failed)
        launchTheApp()
        try audit(.welcome)

        startPlanning()
        try audit(.transport)

        choose(.bicycle)
        try audit(Transport.bicycle.equipment)

        confirmTheEquipment(for: .bicycle)
        try audit(.area)

        choose(.cityCenter)
        try audit(.hours)

        enterHours("20")
        try audit(.plan)

        sendThePlan()
        expectAMessage(on: .plan)
        try audit(.plan)

        sendThePlan()
        try audit(.completion)
    }

    func testTheRequestToUpdatePassesTheAccessibilityAudit() throws {
        launchTheApp(configuredWith: .unknownStep, expecting: .updateRequired)
        try audit(.updateRequired)
    }
}

private extension AccessibilityAuditTests {
    /// Waits for the screen, then runs the system audit against the app's visible interface.
    ///
    /// The audit measures contrast on a picture of the screen, so it misjudges text cut by the edge of the scrolling content.
    /// Such text is not excused: it is scrolled into view whole and audited again, once for each text.
    func audit(_ screen: AccessibilityID.Screen, file: StaticString = #filePath, line: UInt = #line) throws {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        page.awaitStillAction(file: file, line: line)
        var auditedWhole: Set<String> = []
        var waiting = try auditVisiblePart(of: page, screen)
        while let label = waiting.first {
            let text = app.staticTexts[label].firstMatch
            XCTAssertTrue(page.revealRowOrText(text), "\"\(label)\" cannot be scrolled into view", file: file, line: line)
            // Scrolling to one text can cut another, which then waits for its own turn unless it already had one.
            let cut = try auditVisiblePart(of: page, screen)
            XCTAssertFalse(cut.contains(label), "\"\(label)\" was not audited whole", file: file, line: line)
            auditedWhole.insert(label)
            waiting = waiting.union(cut).subtracting(auditedWhole)
        }
    }

    /// Returns the labels of the texts that were cut by the edge and still need an audit.
    ///
    /// The system stops an audit that has not finished after 15 seconds, which happens on a slow CI machine when the app stalls.
    /// Such an audit gave no verdict, so it runs again; an issue it did find is never retried here.
    func auditVisiblePart(of page: ScreenPage, _ screen: AccessibilityID.Screen) throws -> Set<String> {
        for attempt in 1..<Self.mostAudits {
            do {
                return try auditOnce(page, screen)
            } catch let error as NSError where error.domain == Self.auditErrorDomain && error.code == Self.auditTimedOut {
                print("Accessibility audit on \(screen) did not finish in time, attempt \(attempt) of \(Self.mostAudits)")
            }
        }
        return try auditOnce(page, screen)
    }

    static let mostAudits = 3

    /// XCTest declares no constants for this error, so they are copied from the one it throws, "Audit failed to complete in time".
    static let auditErrorDomain = "com.apple.xcode.xctest.accessibilityAudit"
    static let auditTimedOut = -56

    func auditOnce(_ page: ScreenPage, _ screen: AccessibilityID.Screen) throws -> Set<String> {
        var cutTexts: Set<String> = []
        try app.performAccessibilityAudit { issue in
            // The audit's own failure names only the issue type, so the element is written to the log, which makes a CI failure traceable to a control.
            let element = issue.element.map { "\($0.elementType) \"\($0.label)\" enabled=\($0.isEnabled)" } ?? "no element"
            print("Accessibility audit on \(screen): \(issue.compactDescription) — \(element)")
            guard issue.auditType == .contrast, let control = issue.element else { return false }
            // Continue is deliberately disabled until the step has a valid selection. WCAG 1.4.3
            // has no contrast requirement for inactive controls, so its muted label is a false positive.
            guard control.isEnabled else { return true }
            let frame = control.frame
            let reading = page.read()
            let whole = page.optionFrame(containing: frame, in: reading) ?? frame
            guard control.elementType == .staticText, !reading.isWhollyVisible(whole) else { return false }
            cutTexts.insert(control.label)
            return true
        }
        return cutTexts
    }
}
