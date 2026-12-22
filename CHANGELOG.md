# Changelog

Every notable change to RouteReady is recorded here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
The version lives in `MARKETING_VERSION` in the Xcode project, and the app's `Info.plist` reads it from there.

## [Unreleased]

### Changed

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

[Unreleased]: https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/compare/v0.0.2...HEAD
[0.0.2]: https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/releases/tag/v0.0.2
[0.0.1]: https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/releases/tag/v0.0.1
