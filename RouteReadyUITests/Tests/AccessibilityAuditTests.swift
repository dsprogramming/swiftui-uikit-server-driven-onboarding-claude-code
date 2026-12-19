import CourierUI
import XCTest

/// Runs XCUITest's accessibility audit on every screen of the flow.
///
/// The large-text walkthrough proves that controls stay reachable; this scenario asks the system's
/// audit for the accessibility problems that layout alone does not show.
final class AccessibilityAuditTests: OnboardingUITestCase {
    func testEveryScreenPassesTheAccessibilityAudit() throws {
        launchTheApp()
        try audit(.welcome)

        startPlanning()
        try audit(.transportMode)

        chooseTransport(at: BundledOption.bicycle)
        try audit(.equipmentReadiness)

        confirmEveryEquipmentItem()
        try audit(.serviceArea)

        chooseServiceArea(at: BundledOption.cityCenter)
        try audit(.weeklyHours)

        enterWeeklyHours("20")
        try audit(.capacitySummary)

        finishSetup()
        try audit(.setupComplete)
    }
}

private extension AccessibilityAuditTests {
    /// Waits for the screen, then runs the system audit against the app's visible interface.
    func audit(_ screen: AccessibilityID.Screen, file: StaticString = #filePath, line: UInt = #line) throws {
        ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        try app.performAccessibilityAudit { issue in
            // The audit's own failure names only the issue type, so the element is written to the log, which makes a CI failure traceable to a control.
            let element = issue.element.map { "\($0.elementType) \"\($0.label)\" enabled=\($0.isEnabled)" } ?? "no element"
            print("Accessibility audit on \(screen): \(issue.compactDescription) — \(element)")
            // Continue is deliberately disabled until the step has a valid selection. WCAG 1.4.3
            // has no contrast requirement for inactive controls, so its muted label is a false positive.
            return issue.auditType == .contrast && issue.element?.isEnabled == false
        }
    }
}
