# Plan and recorded decisions

This document records the current design so future changes do not silently replace earlier trade-offs.

## 1. Decisions

### D1 — Platform and language

Use Swift 6 and target iOS 18+. Package manifests also declare macOS 15 so platform-independent targets can run through `swift test` on the host.

### D2 — Package ownership

Use three local packages: `AppToolkit`, `CourierOnboarding`, and `AppComposition`. Their six production targets make ownership and import direction compiler-visible.

### D3 — Navigation

Use UIKit navigation with SwiftUI screen content. `AppNavigation` owns the router seam; feature screens never push or pop themselves.

The seam carries the full stack vocabulary the flow uses: `setRoot`, `push`, `pop`, and `popToRoot`. A screen expresses backward movement as an `OnboardingNavigationRequest` and the coordinator performs it, so `Coordinator` and `NavigationRouter` declare only members with a real caller.
`Coordinator` declares `stop()` next to `start()` because both coordinators own cancellable work, and an owner replacing one has to be able to release it.

### D4 — Domain-centered dependency direction

Keep `CourierDomain` independent. `CourierData` maps external representation into domain values, while `CourierUI` consumes only domain values and UI infrastructure.

### D5 — Configuration-driven flow

Allow configuration to order supported middle steps, but validate unique IDs, one instance of every supported kind, lifecycle positions, and `requires`/`produces` contracts before execution.

### D6 — Atomic definition loading

Load flow and product resources concurrently, map both, and publish one `OnboardingDefinition`. On any failure, replace both sections with one compiled-in fallback.

### D7 — Typed option identity

Treat wire strings as external IDs only. Map them to closed domain enums in `CourierData`; unknown IDs are ignored or cause validation failure when completeness is lost.

Equipment items are the exception and are mapped strictly: an unrecognized equipment identifier fails mapping and therefore falls back to the built-in definition.
Ignoring one would remove a requirement the courier is supposed to confirm without any signal, and a configuration that legitimately adds an equipment item has to raise `version`, which already forces the same fallback.

### D8 — Transport-specific equipment

Equipment readiness requires transport selection. Every configured transport has a non-empty, unique requirement list. Changing transport clears prior readiness.

### D9 — Capacity estimate

Calculate `weekly hours × base stops per hour × transport multiplier × area multiplier` with `Decimal`, round down once, and present the result as a non-guaranteed estimate.

### D10 — Async ownership

The coordinator protects configuration loading and screen callbacks with identities so cancelled or stale work cannot replace current UI state.

### D11 — Data source scope

Use bundled JSON through a resource-loading port. Add HTTP, caching, retries, and authentication only when a real remote contract exists.

### D12 — Testing

Use Swift Testing. Prioritize flow dependencies, invalid configuration, fallback atomicity, parsing boundaries, navigation behavior, view-model completion, and composition assembly.

A type that exists only where UIKit does is tested behind `#if canImport(UIKit)` in its own package test target and run against a simulator through `Scripts/test.sh --uikit`, which `Scripts/verify.sh` includes. This is how `UIKitNavigationRouter` and `NavigationBackObserver` are covered: a fake proves the protocol contract, but only the adapter itself can prove that it installs a navigation delegate, owns it against a weak reference, and reports the index of the screen now on top. Where UIKit declines to act outside a running application, the test asserts the call the adapter makes rather than a stack state that never changes.

### D13 — Dependencies

Keep third-party dependencies at zero until a concrete need outweighs the additional ownership and update cost.

### D14 — Git control

AI tooling may inspect and stage changes but must never commit or push. It prints a ready-to-paste command for the user.

### D15 — End-to-end automation

Drive the six-step flow through XCUITest in a `RouteReadyUITests` target, replacing the manual simulator walkthrough the Definition of Done used to require.

The suite addresses the elements by structural accessibility identity rather than by screen copy, so wording changes and TD3 localization cannot break it. Those identities live in `AccessibilityID` inside `CourierUI`, which the test target links so one declaration serves both sides.

It stays out of `Scripts/verify.sh` and runs through `Scripts/uitest.sh`, because booting a simulator and driving the flow costs about two minutes against milliseconds for the package tests. Swift Testing does not cover UI automation, so this is the one place where XCTest remains the right tool.

The script addresses the simulator by UDID rather than by name. A bare name leaves the runtime to `xcodebuild`, which resolves it as the newest installed iOS and then fails to find the device when the named iPhone exists only on an older one. `UITEST_DEVICE` still accepts either a name or a UDID, and a name is resolved against the available list before the destination is built.

The target separates scenarios, step vocabulary, pages, and shared base behavior into their own folders. A scenario reads as what a courier does and contains no element query; a page holds the queries for one step and asserts nothing about intent. The layering costs more files than six screens strictly need, and it is kept because the repository exists to show the structure a larger suite would require.

Large-text coverage asserts that a step can scroll, not that its controls are reachable. Measured on a scaffold with its scroll view removed, every control stayed on screen and hittable while the rows lost a third of their height and began to overlap the footer, so reachability alone would have passed a broken layout. Visual truncation stays a manual check, because an accessibility label reports the full string whether or not it is drawn, and snapshot testing would mean a third-party dependency that decision D13 excludes.

Empty `Given`/`When`/`Then` wrappers are deliberately absent. They carry no behavior, their words are interchangeable, and they appear in no report, so the readability they suggest is already supplied by step names. `XCTContext.runActivity` is the tool to reach for if the report ever needs grouped steps.

## 2. Configuration contract

The current local source uses `flow.json` and `config.json`. A production source should expose both sections under one revision so the repository cannot pair unrelated versions. Details live in `docs/CONFIGURATION.md`.

## 3. Test strategy

| Risk | Primary verification |
|---|---|
| Invalid step ordering or missing prerequisites | `OnboardingFlowValidator` scenarios |
| Stale equipment after transport changes | `OnboardingFlow` session test |
| Partial or locale-specific numeric input | `WeeklyHoursParser` parameterized tests |
| Incomplete multipliers or requirements | Domain construction and mapper tests |
| Corrupt or mismatched resources | Atomic fallback test |
| Stale loads and callbacks from screens the user left | `OnboardingCoordinator` tests driven through a fake router |
| UIKit navigation integration | Router seam tests on the host, `UIKitNavigationRouterTests` on a simulator, plus the app build |
| Incorrect concrete assembly | `AppCompositionTests` |
| A flow that passes unit tests but breaks for a courier | `RouteReadyUITests` through `Scripts/uitest.sh` |

Coverage percentage is not a target; behavior at architectural and product boundaries is.

## 4. Work blocks

| Block | Scope | Status |
|---|---|---|
| 0 | Repository, Xcode project, lint, and verification scripts | Implemented |
| 1 | AppToolkit navigation and design-system seams | Implemented |
| 2 | Courier domain values, flow contracts, and capacity use case | Implemented |
| 3 | Versioned resources, mapping, validation, and fallback | Implemented |
| 4 | Coordinator, view models, and SwiftUI screens | Implemented |
| 5 | Transport-dependent equipment readiness | Implemented |
| 6 | Composition, documentation, and AI workflow | Implemented |

The status command verifies implementation from the filesystem and checks rather than trusting this table.

## 5. Deferred work

| ID | Deferred item | Revisit trigger |
|---|---|---|
| TD1 | HTTP configuration source | A versioned server endpoint and ownership policy exist |
| TD2 | Caching and offline expiry | Remote configuration is introduced |
| TD3 | String Catalog localization | A second supported locale or copy-management workflow exists |
| TD4 | Analytics | Events, consent, and data-retention requirements are defined |
| TD6 | Production forecasting | Historical operational data and an accuracy target exist |

TD5 covered end-to-end UI automation and is no longer deferred; it was implemented as decision D15. Identifiers are not renumbered, because they are referenced from commits and reviews.

## 6. Product assumptions

| ID | Working assumption |
|---|---|
| P1 | Weekly availability means actively accepting and completing deliveries, not total logged-in time |
| P2 | A stop is one completed pickup or drop-off location used only for planning |
| P3 | Every configured equipment item must be confirmed before continuing |
| P4 | The service-area choice represents the expected majority of weekly work |
| P5 | The capacity estimate is informative and does not promise available orders or earnings |
