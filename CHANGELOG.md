# Changelog

Every notable change to RouteReady is recorded here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
The version lives in `MARKETING_VERSION` in the Xcode project, and the app's `Info.plist` reads it from there.

## [Unreleased]

### Changed

- The contract of the flow and of the answers is `v0.1.0` of `server-driven-app-contracts`: the same files as the former `v1.0.0`, numbered as an early release.

### Fixed

- Going back to the hours no longer opens the keyboard over Continue: the keyboard closes when the next step opens.

## [0.1.0] — 2026-12-25

### Added

- The flow is server-driven: one JSON document has the questions, the texts, the order, the conditions, and the estimate, so a new question needs no new version of the app; every example of `server-driven-app-contracts` is a test.
- The contract of the flow and of the answers is `v1.0.0` of `server-driven-app-contracts`.
- A flow with a required step the app does not know shows a request to update the app.
- Send plan on the summary builds the document of `server-driven-app-contracts` and shows what became of it: a failure can be tried again, a rejected answer opens its step, and an outdated flow is loaded again with the answers that still fit; decision D26 records it.
- `ROUTEREADY_PLAN_RESULTS` lets a debug build answer a plan like a server.
- `--device` chooses the simulator of `Scripts/uitest.sh`, `Scripts/test.sh`, and `Scripts/verify.sh`, so two parts of the end-to-end suite can run side by side.

### Changed

- A step skipped by a condition works with Back; decisions D24 and D25 record how the flow and its path work.
- The equipment confirmed for a transport is kept after changing to another transport and back, instead of being cleared.
- The button of the summary is Send plan instead of Finish setup, and the completion screen says that the plan was sent nowhere, because there is no server yet.
- The summary counts the equipment as "4 of 4", the messages about a wrong number no longer name the hours, and the completion screen repeats the caption of the estimate.
- `flow.json` is the only configuration file; `config.json` and version 1 of the contract are gone, and so is `ROUTEREADY_RESOURCE_CONFIG`.

### Fixed

- CI retries a failed end-to-end scenario again: the asynchronous `tearDown` ended the test process on a failed assertion, so the retry never ran.
- CI stops an end-to-end scenario after ten minutes and retries it in a new process, instead of hanging until the two-hour limit of the job.
- The end-to-end suite waits up to 60 seconds for the launch and 20 seconds for a step, so an app that stalls for some seconds on a slow CI machine no longer fails a scenario.
- The end-to-end suite passes on a closed iPhone Duo, where the system puts Back at the side of the screen, and on an iPad, which does not take a very short drag for a scroll.

## [0.0.3] — 2026-12-25

### Added

- The release carries `RouteReady-simulator-debug.zip`, the debug app for simulators on Apple silicon and Intel, so a test tool in another repository can install it without building the project.
- `LocalPackages/DesignSystem` is a package of its own with the tokens, icons, illustrations, and components of design 5.0, described in [docs/design/DESIGN-SYSTEM.md](docs/design/DESIGN-SYSTEM.md) and recorded as decision D22.
- Every screen has a light and a dark appearance, and the app has an icon in three variants and an illustrated launch screen.
- INV-12 rejects a colour, font, size, or system image stated in a screen, and 32 tests pin the tokens, asset names, contrast, layouts, and when a picture or fixed buttons show.
- The app runs on iPad in every orientation, and iPhone Duo has layouts for the closed, the open, and the partly folded screen, as decision D23 records.
- [docs/design](docs/design/README.md) is a documentation section of its own with the design system, every screen, the adaptive layouts, the original pictures, and the order of work for a port.
- `Scripts/design-kit.sh` draws every token, component, illustration, and scene on one sheet, in light and dark, from the app's own components.
- A 17th end-to-end scenario turns the device in the middle of the flow and checks that the step and the answer stay.
- An 18th scenario sends the longest equipment list a configuration can hold and scrolls to every item, and the large-text scenario now scrolls to every option too.
- On a phone, the transport and equipment steps show the town, the road, and the parcel or the car behind the title while the content fits without scrolling and the text is not larger than the default.

### Fixed

- Before iOS 26, scrolled content no longer shows through the clock and the Back control.
- The accessibility audit scrolls to text cut by the edge of the screen and checks it whole, instead of misjudging the half it sees.
- The accessibility audit runs again when the system stops it after 15 seconds without a verdict, which made the scenario fail on slow CI machines.

### Changed

- The end-to-end suite takes under three minutes instead of ten on the same simulator: it reads the screen in one request, no longer loses a second on every wait, and turns animations off.
- CI runs on `macos-15-intel` with Xcode 26.3 by default, because `macos-latest` often gives no machine; a manual run can still choose another image.
- The handbook scripts are updated to 0.6.0: `Scripts/handbook/hb merge` merges the chain of pull requests with a question before every change, and `Scripts/handbook/hb ci` shows, waits for, and explains CI runs.
- Every screen is restyled to design 5.0; copy, navigation, validation, and accessibility identifiers stay the same.
- Return ends the input of weekly hours instead of adding a line.
- In a window lower than 700 points two buttons share a line.
- VoiceOver announces which card is selected, and screen titles are headings.
- Every primary and secondary action spans the screen between equal margins, so stacked buttons have the same width whatever their titles say.

## [0.0.2] — 2026-12-19

### Added

- Recorded decision D21: Ukrainian localization stays deferred as TD3 until the first government or Ukrainian customer.
- A 16th end-to-end scenario runs XCUITest's accessibility audit on every screen, and the contrast-safe palette, scaling estimate font, and growable hours field fix what it found.
- `AGENTS.md` states the data policy and the expected sandbox mode, and `.claude/settings.json` enables Claude Code's Bash sandbox with the Xcode and SwiftPM write exceptions recorded in the workflow document.
- [docs/DELIVERY.md](docs/DELIVERY.md) is the delivery runbook for the CI triggers, macOS runner choice, releases, and the `ui-test-results` result bundle; `/release-check` now prints a signed tag command.
- The README links [RouteReady for the web](https://github.com/dsprogramming/typescript-server-driven-onboarding-playwright), the browser port built from this app's v0.0.1 specification, from its header, its introduction, and its status table.
- A GitHub Actions workflow runs `Scripts/verify.sh` and the end-to-end suite on every push to `main`, every pull request, and on demand with a choice of macOS runner image, keeps the UI test result bundle as an artifact, and publishes a GitHub release for a version tag only after both pass, as decision D20 records.
- `AGENTS.md` holds the rules for any coding agent, and `CLAUDE.md` imports it and adds only the Claude Code workspace, as decision D19 records.

### Fixed

- CI actions are pinned to their release commit SHAs, Dependabot checks the `github-actions` ecosystem weekly, and the downloaded SwiftLint zip is verified by SHA-256 before it is used.
- The CI gate job has the constant display name `Gate` on every runner, so a branch ruleset can require it; the chosen runner appears in the run name and the **Show the toolchain** step.
- The README test counts match what `Scripts/verify.sh` reports, and the script now fails when the counts in the README drift from the test runs.
- The README no longer says the repository has no git tag and no `MARKETING_VERSION`; it now names the `v0.0.1` tag and the version in the Xcode project.
- The UIKit adapter tests compile with Xcode 16 again: their screen factories are isolated to the main actor, which the iOS 18 SDK requires for `UIViewController()` and the iOS 26 SDK no longer enforces.
- At accessibility text sizes, the scroll view no longer clips the badge of the Welcome screen's account icon: the screen margin now sits inside the scroll view, which also moves the scroll indicator to the screen edge.

## [0.0.1] — 2026-12-17

The first tagged version: a complete, tested reference implementation of the courier onboarding flow, and the baseline that later ports of the app start from.

### Added

- A six-step onboarding flow: Welcome, transport, required equipment, service area, weekly availability, and a capacity summary.
- A completion screen that replaces the stack after the summary, restates the weekly estimate, and offers Plan another week, which starts again with empty answers.
- Configuration-driven steps from `flow.json` and product rules from `config.json`, with atomic fallback to a built-in definition when either section fails to load, decode, map, or validate.
- A capacity estimate computed in `Decimal` and rounded down once.
- Three local Swift packages with compiler-enforced boundaries: `AppToolkit`, `CourierOnboarding`, and `AppComposition`.
- UIKit navigation hosting SwiftUI screens, with stale-callback protection and Back that rewinds the flow while keeping answers.
- A debug-only launch-environment override that lets end-to-end tests supply a configuration section through the same validation as a bundled file.
- 70 Swift Testing tests in 15 suites and 15 end-to-end XCTest scenarios, with every product behavior mapped to its tests in [docs/TESTING.md](docs/TESTING.md).
- Eleven executable architecture and product invariants with a self-test.
- A Claude Code workspace in Git: project instructions, four skills, four agents, eight commands, three hooks, permissions, and a test for every hook.
- Nine documents under [docs](docs/README.md), including decisions D1 to D18 and the review backlog R1 to R25.

### Known limitations

- No continuous integration: every gate runs when a person runs it.
- Nothing is persisted between plans, and no configuration is fetched over the network.
- The remaining gaps are listed in the README under [What is missing](README.md#what-is-missing).

[Unreleased]: https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/releases/tag/v0.1.0
[0.0.3]: https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/releases/tag/v0.0.3
[0.0.2]: https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/releases/tag/v0.0.2
[0.0.1]: https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/releases/tag/v0.0.1
