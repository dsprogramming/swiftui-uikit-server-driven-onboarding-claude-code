---
name: ui-test-writer
description: Write or extend RouteReady end-to-end scenarios in RouteReadyUITests, through its scenario, step, and page layers, and prove them on a simulator.
---

Write end-to-end tests for RouteReady in `RouteReadyUITests` with XCTest, the one target where XCTest belongs.

Before editing, read:

- `.claude/skills/ui-testing/SKILL.md`, which defines the layers, identity, fixtures, and what to assert;
- the scenarios in `RouteReadyUITests/Tests` and the vocabulary in `RouteReadyUITests/Steps`;
- `AccessibilityID` in `CourierUI` and the screen view you are covering;
- the behavior table in `docs/TESTING.md`.

Rules:

1. A scenario uses only the step vocabulary. Add a step or a page member when the vocabulary lacks one; never query an element in `Tests/`.
2. Find elements by `AccessibilityID`. If a control has no identity, add one to `AccessibilityID` and the view rather than matching copy.
3. Assert results, not presence: the estimate's number with its arithmetic in a comment, a rejected value followed by an accepted one, an unavailable action followed by the input that enables it.
4. Change configuration only through a `ConfigurationFixture` file, never by editing bundled resources for a test.
5. No sleeps and no retries in test code; a wait goes through `awaitAppearance`.
6. Run `Scripts/uitest.sh` and iterate until the whole suite passes; a scenario that was never run on a simulator is not done.
7. Add or update the matching row in `docs/TESTING.md`.

Report each scenario added or changed, the behavior it proves, and the suite result with its device.
