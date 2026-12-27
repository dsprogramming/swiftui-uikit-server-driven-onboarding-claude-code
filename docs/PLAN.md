# Plan and recorded decisions

This document records the current design so future changes do not silently replace earlier trade-offs.

## 1. Decisions

### D1 — Platform and language

Use Swift 6 and target iOS 18+ on iPhone and iPad. Package manifests also declare macOS 15 so platform-independent targets can run through `swift test` on the host.

### D2 — Package ownership

Use four local packages: `AppToolkit`, `DesignSystem`, `CourierOnboarding`, and `AppComposition`. Their six production targets make ownership and import direction compiler-visible.

### D3 — Navigation

Use UIKit navigation with SwiftUI screen content. `AppNavigation` owns the router seam; feature screens never push or pop themselves.

The seam carries the full stack vocabulary the flow uses: `setStack`, `push`, and `pop(to:)`, which returns to any earlier screen by its index. A screen expresses backward movement as an `OnboardingNavigationRequest` and the coordinator performs it, so `Coordinator` and `NavigationRouter` declare only members with a real caller.
`Coordinator` declares `stop()` next to `start()` because both coordinators own cancellable work, and an owner replacing one has to be able to release it.

### D4 — Domain-centered dependency direction

Keep `CourierDomain` independent. `CourierData` maps external representation into domain values, while `CourierUI` consumes only domain values and UI infrastructure.

### D5 — Server-driven flow

The flow decides what is asked, in which words, in which order, and under which condition, and the app knows five types of steps.
It checks what it needs to work: unique IDs, one summary at the end, and references only to earlier steps.
Until version 2 the app allowed only an order of six known steps.

### D6 — One flow or the built-in one

A flow is used as a whole or not at all.
A flow the app cannot read is replaced by the built-in one, so a courier can always go on.
A required step the app does not know is different: going on without it would lose a question, so the app asks for an update.

The built-in flow is the JSON file in the app, a copy from the specification, and not a second description of it in Swift.
A missing or broken file would stop the app at launch, and a package test that reads it stops such a build first.

Rejected alternative: a fallback written in Swift survives a missing resource, but it is another copy of every question and text, and nothing would force the two to agree.

### D7 — Option identity

The ID of a step or an option is text from the flow, wrapped in a type of its own, and the app only compares it.
Until version 2 the options were Swift enums, so the compiler checked them, and every new option needed a new app.
The rules of `FlowDefinition` and the examples of the specification do that check now, and INV-10 keeps IDs of a particular flow out of the code.

Icons and pictures stay enums, because their artwork is in the app.

### D8 — Equipment depends on transport through conditions

The flow has one equipment step for each transport, each with its own `when`, so the app has no rule about equipment.
Nothing is cleared when the transport changes: the path changes, and the equipment confirmed for the first transport is there again when the courier returns to it.
Change transport leads to the choice named in the condition, however many screens are between.

### D9 — Estimate

The flow gives a base and factors, and the app multiplies them with `Decimal`, rounds down once, and shows the result in the unit of the flow.
The built-in flow multiplies weekly hours, 2.4 stops per hour, and the multipliers of the transport and the area, and says that the estimate is not a guarantee.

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

It stays out of `Scripts/verify.sh` and runs through `Scripts/uitest.sh`, because booting a simulator and driving the flow costs minutes (about four for the current scenarios) against milliseconds for the package tests. Swift Testing does not cover UI automation, so this is the one place where XCTest remains the right tool.

The script addresses the simulator by UDID rather than by name. A bare name leaves the runtime to `xcodebuild`, which resolves it as the newest installed iOS and then fails to find the device when the named iPhone exists only on an older one. `UITEST_DEVICE` still accepts either a name or a UDID, and a name is resolved against the available list before the destination is built.

The target separates scenarios, step vocabulary, pages, and shared base behavior into their own folders. A scenario reads as what a courier does and contains no element query; a page holds the queries for one step and asserts nothing about intent. The layering costs more files than seven screens strictly need, and it is kept because the repository exists to show the structure a larger suite would require.

Large-text coverage asserts that a step can scroll, not that its controls are reachable. Measured on a scaffold with its scroll view removed, every control stayed on screen and hittable while the rows lost a third of their height and began to overlap the footer, so reachability alone would have passed a broken layout. Visual truncation stays a manual check, because an accessibility label reports the full string whether or not it is drawn, and snapshot testing would mean a third-party dependency that decision D13 excludes.

Empty `Given`/`When`/`Then` wrappers are deliberately absent. They carry no behavior, their words are interchangeable, and they appear in no report, so the readability they suggest is already supplied by step names. `XCTContext.runActivity` is the tool to reach for if the report ever needs grouped steps.

### D16 — Completion screen

An accepted plan replaces the whole navigation stack with a completion screen that restates the estimate and offers one action, Plan another week.

Before this decision, Finish setup reached `RootCoordinator`, which only wrote a log line, and the coordinator had already deactivated the summary, so both of its buttons stopped responding and the courier was left on a dead screen.

The completion screen follows the flow rather than belonging to it. It is not a step, so a flow can neither move nor drop it; the summary gives its texts, and it repeats the answers and the estimate.
`OnboardingCoordinator` installs it, because it already owns every navigation move of the feature; the application layer still hears about completion through `onFinish`, after the screen is up.

Replacing the stack rather than pushing is deliberate: Back cannot reopen a step whose answers are committed, and the empty step stack makes the root index the router reports for the new screen a no-op.
Plan another week restarts the loaded flow with `FlowProgress.restart()`, which discards the answers, rather than loading again, so the new plan starts at once.
Start over on the summary keeps its meaning as a review from the top with every answer kept; the two actions are now distinct and both are pinned by tests.

Nothing is persisted, and the screen says so.
Until there is a server, it also says that the plan was sent nowhere (D26).

### D17 — Configuration override for automation

End-to-end tests need flows other than the bundled one to prove new questions, another order, the fallback, and the limits of a number through the real screens.

A debug build reads the flow from the launch environment when one is present there, through `EnvironmentFlowLoader` in `CourierData`, and from the bundle otherwise. `AppComposition` installs it under `#if DEBUG`, so a release build has no such path at all. The variable name is owned by `CourierData`, and the UI test target links that product to use it, the same way it links `CourierUI` for `AccessibilityID`.

The override replaces bytes only. The reader, the rules, and the fallback all still run, so a fixture can exercise a rule but cannot bypass one.

The answers to a sent plan are chosen the same way, through `EnvironmentPlanSender`, because every answer of a server has to be seen before there is one (D26).

Rejected alternatives: a launch argument that selects a named bundled fixture would put test data into the shipping bundle; a file path into the host file system works on a simulator only by accident of its sandbox; a test-only scheme with different resources would test a different build from the one that ships.

### D18 — Agent guardrails are programs with tests

A rule an agent must follow is enforced by a permission or a hook wherever it can be, and every hook has a self-test that `Scripts/verify.sh` runs.

Permission rules in `.claude/settings.json` match the start of a command only, so a chained, wrapped, or globally-optioned form such as `git -C . commit` passes them. `guard-bash.py` reads the whole command line on `PreToolUse` and refuses commits, pushes, history rewrites, network clients, secret reads, GitHub writes, and privilege escalation wherever they appear. It is defence in depth for a cooperative agent and does not claim to be a sandbox.

A hook that silently stops working is worse than no hook, because people keep trusting it. `Scripts/test-hooks.sh` drives each hook with the payload Claude Code sends, and a mutation of any blocking exit makes it fail. The lint hook reports a missing SwiftLint to the agent instead of passing quietly.

### D19 — One instruction file for every agent

The rules for an agent live in `AGENTS.md`, the file Codex and a growing number of other coding agents read at the repository root.
`CLAUDE.md` imports it with `@AGENTS.md` and adds only the Claude Code workspace, so a reviewer can run the repository under another agent without a second, drifting copy of the rules.

The task guides stay under `.claude/skills/`, where Claude Code loads them automatically, and `AGENTS.md` links them by path for every other agent.

Enforcement is not portable, and the file says so: hooks and permissions run only in Claude Code, and under another agent the process rules rest on that agent and its sandbox.
What every agent meets is `Scripts/verify.sh`, which fails a change that breaks a boundary, an invariant, lint, or a test, whoever wrote it.

Rejected alternatives: two full copies would drift; a symbolic link from `CLAUDE.md` to `AGENTS.md` would leave no place for Claude-specific content and is fragile on some checkouts.

### D20 — Continuous integration and releases

`.github/workflows/ci.yml` runs the repository's own scripts on a GitHub-hosted macOS runner rather than restating their steps in YAML, so a green run means what a green local run means and the two cannot drift.

`Scripts/verify.sh` runs first, and `Scripts/uitest.sh` runs only after it passes, because the end-to-end suite costs ten times as long.
Both run as steps of one job on one runner rather than as two jobs: the first run waited for a second macOS runner until GitHub gave up with "The job was not acquired by Runner", because hosted macOS capacity is scarce, and one job asks for a runner once.
The same shortage cancelled a rerun, so a manual run can choose the image, and each image has its own queue.
Since 2026-12-23 pushes and pull requests run on `macos-15-intel` instead of `macos-latest`: on that day three of six attempts on `macos-latest` got no machine, and a slower run that starts is worth more than a fast one that is cancelled.
On the macOS 15 images the workflow selects Xcode 26.3, because the default Xcode 16.4 prints no suite counts for the README check.
Both run on every push to `main`, every pull request, and every version tag, and either can be started by hand with an optional simulator name.
The repository is public, so the macOS minutes cost nothing, and running the end-to-end suite on every pull request is affordable.

In CI only, a failed scenario is retried once with `-retry-tests-on-failure`, and the `.xcresult` bundle is uploaded whatever the result; the bundle records the retry, so a flake is visible rather than absorbed.
Since 2026-12-25 a scenario is stopped after ten minutes, because a hung simulator held the run of the `v0.0.3` tag for two hours.
Stopping a scenario ends the test process, and a retry in the same process is then lost, so the retry runs in a new one with `-test-repetition-relaunch-enabled YES`.
Its price is that the second pass repeats the whole suite, about a quarter of an hour, but only after a failure.
Since 2026-12-27 `Scripts/uitest.sh` starts the simulator and waits for it before the build, because one run failed before its first scenario with "Timed out while loading Accessibility", which a retry of scenarios cannot help.
SwiftLint is pinned to the version the repository was linted with, because strict mode turns a new rule in a newer release into a failure that has nothing to do with the change.

A version tag runs the same gate and, only if both scripts pass, publishes a GitHub release whose notes are that version's section of `CHANGELOG.md`, with relative links rewritten to the tag.
The release carries one file, the debug app for simulators on both architectures, because the shared Appium suite lives in another repository and tests an app it does not build.
It is a debug build, since only that one accepts a configuration from the launch environment (D17), and there is no build for a device, which would need a signing identity in CI.
A person still creates and pushes the tag, which keeps decision D14 intact: no agent publishes.

Rejected alternatives: Xcode Cloud ties the pipeline to an Apple account a reviewer cannot see; restating each step in YAML would let CI and the scripts disagree; running only `Scripts/verify.sh` in CI would leave the most expensive gate to memory.

### D21 — Ukrainian localization stays deferred

Ukrainian localization stays deferred as TD3. Its trigger is now the first government or Ukrainian customer: that is the point at which a second supported locale and an owner for the translated copy exist, and neither does today, so the app and its flow remain English-only.
When the trigger fires, the work is a String Catalog with `en` and `uk` for the texts of the app, and a flow in the language the app asks the server for, because one document never carries several languages; the structural accessibility identifiers already keep the UI suite independent of copy.

Rejected alternative: starting localization now, without a second locale or a translation owner to validate the copy.

### D22 — The design system is its own package

`LocalPackages/DesignSystem` owns every colour, text style, distance, size, icon, and illustration of design 5.0, together with the components built from them.
It was a target inside `AppToolkit`; it is now a package of its own, because it changes with the design rather than with navigation, and because ports of the app read it as the specification of the appearance.

Token names are the names of the design specification, and tests pin their values, so a port can compare itself with a tagged version.
Screens may not state a style value of their own, and INV-12 fails a change that does.

Back stays the system control, styled rather than redrawn, so its gesture, menu, and accessibility keep working.
An illustration appears only while the whole content fits beside it, so a small screen or large text loses decoration before it loses content.

Rejected alternatives: keeping the target inside `AppToolkit` would tie two unrelated reasons to change; generating the tokens from JSON would add a build step for values that change once per design.

### D23 — The window decides the layout

RouteReady runs on iPhone, iPhone Duo, and iPad with one view per screen.
`ScreenLayout` chooses one of four arrangements from the size class and the window, and `OnboardingScaffold` is the only place that applies it.
The device model and the orientation are never asked about, so a resized window, an unfolded phone, and a future port to a tablet or a desktop browser follow the same rule.

The content keeps its identity in every arrangement, so folding or turning the device loses neither the text being typed nor its focus.
Pictures for wide windows are assembled from vector parts, because one drawing cannot fit every shape.
The number keyboard is the one place that reads the device kind, because the popover of the iPad number pad depends on the device rather than on the window.

The fold is read through an API of iOS 27.1 behind a compiler check, so the project still builds with an older Xcode.

Rejected alternatives: separate iPad screens would duplicate every step; stretching the phone column would leave a tablet mostly empty.

### D24 — The flow remembers its path

The path is worked out from the answers in one place, `FlowDefinition.path(for:)`, and `FlowProgress` keeps the position on it.
A position in the navigation stack is a position on that path, not an index in the list of steps.
Before this, a step skipped by a condition would have shifted the two against each other, and Continue after Back would have opened the same screen again.

The first version of this decision stored the path; since version 2 of the flow a condition looks only at earlier steps, so an answer cannot change the path behind the courier, and a number is enough.

Rejected alternative: keeping a single position and storing the skipped steps next to it, because two values would have to agree after every Back.

### D25 — The server describes the flow, and the answers go back once

Version 2 of the flow belongs to a repository of its own, `server-driven-app-contracts`, because every platform and the backend read it.
It is one JSON document for the whole flow: the questions, the texts, the order, the conditions, and the estimate.
The app knows five kinds of steps: information, one choice, several choices, an input, and the summary.
A condition is a flat list in which every line has to be true, and a line names one or several options of an earlier choice.

A required step the app does not know stops the flow with a request to update; an optional one is skipped and reported.
The answers are sent once, after the courier presses Send plan on the summary.
Everything is in English for now, and progress is not saved.

D5 to D9 say how the app does its part with the flow, and D26 with the answers.
The order of work is in [FLOW-V2-REVIEW.md](FLOW-V2-REVIEW.md#7-plan).

Rejected alternatives: a request for every step would make each screen wait for the network, and is worth it only when the server has to decide the next step from data the app does not have; nested conditions would need an editor and a debugger of their own.

### D26 — Sending a plan

Send plan on the summary hands the plan to `PlanSending`, a port of `CourierDomain`, and the summary stays until there is an answer.
`CourierData` builds the document of `server-driven-app-contracts`, so its format stays there like the format of the flow.

| Answer | What the courier sees |
|---|---|
| Accepted | The completion screen in place of the whole stack (D16) |
| Failed: no connection, a server error, or a document the server cannot read | The summary with a message and Try again |
| One answer is rejected | The step of that answer with a message, and every answer kept |
| The flow is out of date | The current flow with the answers that still fit, opened at the first question without one, or at the summary |

A plan keeps its `submissionId` while its answers are the same, so a retry cannot become a second plan.
A changed answer makes a new one, and so does the next plan after an accepted one, even with equal answers.

Back and Start over work while a plan is being sent: they cancel the sending, and a late answer changes nothing on the screen.
Blocking them would lock a courier on a bad connection until the timeout.
The price is that the server may have stored a plan the courier then changes, so the backend has to decide what a second plan for the same week means.

There is no server yet, so `DevicePlanSender` builds the document, sends it nowhere, and accepts it, and the completion screen says so.
A debug build can be told through the launch environment to fail, reject, or wait, which is how every row above is tested on the screen.
With a server, only the sender changes.

Rejected alternatives: sending in the background and showing the completion screen at once would hide a failure from the only person who can act on it; keeping the plan on the device for a later retry needs the persistence that is deferred.

## 2. Configuration contract

One document, `flow.json`, under one `revision`. Its contract is version 2 of `server-driven-app-contracts`, and what is particular to this app is in [CONFIGURATION.md](CONFIGURATION.md).

## 3. Test strategy

| Risk | Primary verification |
|---|---|
| The app and the specification drifting apart | Every example of `server-driven-app-contracts` is a test |
| An answer to a step that left the path being shown or counted | Plans of the specification and `FlowReview` tests |
| A skipped step that shifts the flow against the navigation stack | `FlowProgress` path tests and an `OnboardingCoordinator` test that goes back past it |
| Partial, locale-specific, or too precise numeric input | `DecimalInputParser` parameterized tests |
| A broken flow, or a step from the future | `FlowRepository` tests and two fixture scenarios |
| Stale loads and callbacks from screens the user left | `OnboardingCoordinator` tests driven through a fake router |
| UIKit navigation integration | Router seam tests on the host, `UIKitNavigationRouterTests` on a simulator, plus the app build |
| Incorrect concrete assembly | `AppCompositionTests` |
| A finished plan that leaves the courier on a dead screen, or a new plan that inherits old answers | `OnboardingCompletionTests`, plus the completion scenarios |
| A rule of the flow enforced in unit tests but not on screen | Fixture scenarios in `RouteReadyUITests` through the debug-only override |
| A flow that passes unit tests but breaks for a courier | `RouteReadyUITests` through `Scripts/uitest.sh` |
| An agent guardrail that stopped guarding | `Scripts/test-hooks.sh` in `Scripts/verify.sh` |

Coverage percentage is not a target; behavior at architectural and product boundaries is.
The full map from each product behavior to the tests that prove it lives in [TESTING.md](TESTING.md#2-behavior-coverage).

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
| 7 | Completion screen, flow fixtures for end-to-end tests, agent guardrails, and the testing document | Implemented |

The status command verifies implementation from the filesystem and checks rather than trusting this table.

## 5. Deferred work

| ID | Deferred item | Revisit trigger |
|---|---|---|
| TD1 | HTTP configuration source | A versioned server endpoint and ownership policy exist |
| TD2 | Caching and offline expiry | Remote configuration is introduced |
| TD3 | String Catalog localization | The first government or Ukrainian customer exists (D21) |
| TD4 | Analytics | Events, consent, and data-retention requirements are defined |
| TD6 | Production forecasting | Historical operational data and an accuracy target exist |
| TD8 | Design-system polish: one list for selection cards, one button with a role, identifiers of the buttons set in the scaffold, one rule that hides icon circles in large text, named widths in `ScreenLayout`, `SceneView` split into its two compositions, and the bubbles of four items kept clear of the status bar on an upright iPad | The next change of the design |
| TD9 | Restore the rule against agent commits on a working copy where a person lifted it for active development; the rule in the repository itself never changes | The iOS release that ends the work on flow version 2, step 5 in [FLOW-V2-REVIEW.md](FLOW-V2-REVIEW.md#7-plan) |

TD5 covered end-to-end UI automation and is no longer deferred; it was implemented as decision D15.
TD7 was the check on iPhone Duo by hand, closed, open, and partly folded, done on 2026-12-25 for release 0.1.0.
Identifiers are not renumbered, because they are referenced from commits and reviews.

## 6. Product assumptions

| ID | Working assumption |
|---|---|
| P1 | Weekly availability means actively accepting and completing deliveries, not total logged-in time |
| P2 | A stop is one completed pickup or drop-off location used only for planning |
| P3 | The built-in flow asks to confirm every equipment item before continuing |
| P4 | The service-area choice represents the expected majority of weekly work |
| P5 | The capacity estimate is informative and does not promise available orders or earnings |
