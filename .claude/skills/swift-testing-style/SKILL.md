---
name: swift-testing-style
description: Load before writing or changing RouteReady tests. Defines Swift Testing conventions, deterministic seams, and risk priorities.
---

# Swift Testing style

Use Swift Testing (`import Testing`) for every package test. Do not introduce Quick/Nimble, Gherkin keywords, or a custom BDD layer.

XCTest is allowed in exactly one place: `RouteReadyUITests`, because Swift Testing does not cover UI automation and `XCUIApplication` is XCTest-only. That target has its own skill, `.claude/skills/ui-testing/SKILL.md`, and runs through `Scripts/uitest.sh`. Anywhere else, XCTest means the test is in the wrong target.

## Test shape

```swift
@Suite("Courier onboarding domain")
struct DomainTests {
    @Test("Going back keeps every answer")
    func rewindKeepsAnswers() throws {
        // Given
        var progress = FlowProgress(try makeFlow([makeChoice("transport", of: ["car"]), makeSummary()]))
        _ = progress.advance(with: .option(OptionID("car")))

        // When
        progress.rewind(to: 0)

        // Then
        #expect(progress.currentAnswer == .option(OptionID("car")))
    }
}
```

Rules:

1. `@Suite` and `@Test` strings are descriptive English behaviors.
2. Function names are concise camelCase summaries.
3. Use Given/When/Then comments when a multi-stage scenario benefits from them; do not add ceremony to one-expression checks.
4. Use `#expect` and `#require`, relying on expression decomposition rather than custom failure messages.
5. Use `@Test(arguments:)` for parsing and boundary tables.
6. Assert typed domain errors and values, not display copy.
7. Drive view models through public intent methods and capture completion callbacks.
8. Keep fakes, fixtures, and helpers in their consuming test target.
9. Use zero artificial delay unless cancellation or stale-result behavior is specifically under test.
10. A type that compiles only where UIKit does goes behind `#if canImport(UIKit)` in its own package test target, and runs through `Scripts/test.sh --uikit` against a simulator. The host run compiles it away, so a test placed there without that command is a test that never executes.
11. Where UIKit refuses to act outside a running application, assert the call the adapter makes through a recording subclass rather than a state that cannot change. `popToRootViewController(animated: true)` is the known case: it returns nil and leaves the stack alone, in a key window as much as out of one.

## Priority order

1. The rules of a flow, through the examples of `server-driven-app-contracts`; a new rule starts as a new example there.
2. The path through the conditions, and answers of steps that left it.
3. Parsing of typed numbers, their limits, and their precision.
4. The version of a flow, unknown steps, the request to update, and the built-in fallback.
5. The estimate and its single round-down.
6. Coordinator cancellation, stale callbacks, and the completion screen that replaces the stack.
7. Navigation-router behavior.
8. View-model completion paths.
9. Concrete composition.

Test where risk lives rather than chasing a coverage percentage. Run `swift test` in the affected package after editing.
