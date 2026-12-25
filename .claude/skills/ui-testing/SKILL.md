---
name: ui-testing
description: Load before writing or changing anything in RouteReadyUITests, adding an accessibility identifier, or adding a configuration fixture for end-to-end tests.
---

# RouteReady end-to-end tests

XCTest lives in exactly one place, `RouteReadyUITests`, because Swift Testing does not cover UI automation.
Package tests follow `.claude/skills/swift-testing-style/SKILL.md` instead.

## Layers

Each layer speaks only to the one below it:

```text
RouteReadyUITests/
├── Tests/      scenarios in the courier's vocabulary, no XCUIElement in sight
├── Steps/      that vocabulary, implemented against pages, plus the expectations a scenario states
├── Pages/      one type per screen, holding the element queries
├── Base/       ScreenPage, the XCTestCase every scenario starts from, and ConfigurationFixture
└── Fixtures/   JSON configuration sections, written exactly as a server would send them
```

1. A scenario reads as what a courier does and what they should see; it never touches an element.
2. A page knows how to reach controls on its screen and asserts nothing about intent.
3. Every step forwards `file` and `line`, so a failure points at the scenario rather than the helper.
4. `ChoicePage` serves both selection steps, mirroring the single `ChoiceView` the app uses for them.

## Identity

- Elements are found by `AccessibilityID` from `CourierUI`, never by display copy, so wording changes and localization cannot break the suite.
- A new screen adds a case to `AccessibilityID.Screen` and passes it to `OnboardingScaffold`; the title carries the identifier.
- A page calls `reveal` before it taps a row, because a row can be below the edge of the screen on a small phone, at a large text size, or in a long list.
- Selectable rows are addressed by position, because configuration decides which options exist; scenarios name the position through `BundledOption`.

## Configuration

- A scenario that needs another configuration launches with `launchTheApp(configuredWith:)` and a `ConfigurationFixture`.
- The fixture travels in the launch environment under `EnvironmentOverrideResourceLoader.environmentKey(for:)`, which this target links `CourierData` to read.
- The app honors it in debug builds only, and it passes through the real decoding, validation, and fallback, so a fixture can never bypass a rule the app enforces.
- A new fixture is a new JSON file in `Fixtures/` plus a case in `ConfigurationFixture` that says in one sentence what it changes.

## What to assert

- Assert the product's result, not that something appeared: the estimate in whole stops through `expectEstimatedStops`, with the arithmetic in a comment beside it.
- Pair every "unavailable" with the action that makes it available, so the test proves the control works rather than that it is broken.
- A rejected value is followed by an accepted one on the same step, for the same reason.
- Never sleep; every wait goes through `awaitAppearance`, which reports against the caller.
- Keep `setUp` and `tearDown` synchronous: after an `async` `tearDown` a failed assertion ends the test process.

## Keeping it fast

- Wait with `appears(within:)`, never with `waitForExistence`, which loses a whole second even when the element is already there.
- Every property of an `XCUIElement` is a separate request to the app, so take one `ScreenPage.read()` to learn more than one frame.
- A reading does not follow the screen; take a new one after a tap, a drag, or a turn of the device.

## Adding a screen

1. `AccessibilityID.Screen` case, used by the screen's `OnboardingScaffold`.
2. A page in `Pages/` and a property for it in `OnboardingSteps`.
3. The steps a courier takes on it, in `Steps/`.
4. A scenario for its own rule, and a line in `testEveryStepStaysUsableAtAccessibilityTextSizes`.
5. A row in the behavior table of `docs/TESTING.md`.

## Running

`Scripts/uitest.sh` builds the app and runs the whole suite on a simulator resolved to a UDID; `UITEST_DEVICE` picks another one by name or UDID.
It is a release gate rather than part of `Scripts/verify.sh`, so run it after changing a screen, an identifier, the coordinator, or a fixture.
