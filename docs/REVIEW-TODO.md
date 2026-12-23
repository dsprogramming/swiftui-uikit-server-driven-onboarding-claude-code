# Review follow-up tasks

This backlog records the findings of the full project review of 2026-08-26 (R1–R16) and of the release-readiness review of 2026-12-17 (R17–R25). It exists so the findings survive the conversation that produced them.

Each task is independently shippable. Run one with `/fix-review R3`, run `/fix-review` with no argument to take the first open task in this table, or run `/fix-review all` to work through the highest remaining severity group in one pass.

A group is meant to become one commit, so a group run stops at the end of its severity rather than continuing into the next one.

Severity means: **DoD** breaks a checkbox in [DEFINITION-OF-DONE.md](DEFINITION-OF-DONE.md), **Correctness** risks wrong behavior, **Polish** is quality that does not change behavior.

A citation of the form `ConfigMapper.swift:14` names the line as it stood at the review, and its link points at the file rather than at that line.
Every one of those line numbers has moved since the findings were closed, so the number records where a problem was and is not a position to jump to.

| ID | Task | Severity | Status |
|---|---|---|---|
| R1 | Fix the truncated capacity disclaimer | DoD | Done |
| R2 | Make onboarding screens scroll at large Dynamic Type | DoD | Done |
| R3 | Cover `OnboardingCoordinator` with tests | DoD | Done |
| R4 | Repair the silent pass in `check-structure.sh` | DoD | Done |
| R5 | Test round-down on a fractional capacity result | Correctness | Done |
| R6 | Make the weekly-hours parser tests assert exact values | Correctness | Done |
| R7 | Remove the trap-on-duplicate-key from `ConfigMapper` | Correctness | Done |
| R8 | Decide how unknown equipment items are handled | Correctness | Done |
| R9 | Back the two unverified INV-10 rules with tests | Correctness | Done |
| R10 | Cover unsupported versions and dropped-step warnings | Correctness | Done |
| R11 | Handle singular copy on the summary screen | Polish | Done |
| R12 | Tighten weekly-hours input ownership and keyboard | Polish | Done |
| R13 | Remove the unused router and coordinator seams | Polish | Done |
| R14 | Align the choice checkmark tint with the equipment screen | Polish | Done |
| R15 | Fix the README dependency graph and the empty directory | Polish | Done |
| R16 | Extract the duplicated equipment fixture in tests | Polish | Done |
| R17 | Give Finish setup a destination instead of a dead screen | Correctness | Done |
| R18 | Close the chained and wrapped forms the permission rules miss | Correctness | Done |
| R19 | Make the "hooks are self-tested" checkbox true | DoD | Done |
| R20 | Stop the lint hook from passing silently without SwiftLint | Correctness | Done |
| R21 | Assert results, not presence, and cover every step's rule end to end | DoD | Done |
| R22 | Prove configuration rules on screen, not only in unit tests | Correctness | Done |
| R23 | Give end-to-end tests their own skill and writer agent | Polish | Done |
| R24 | Describe the reviewer with Bash honestly, and align the commit formats | Polish | Done |
| R25 | Map every product behavior to the tests that prove it | Polish | Done |

---

## R1 — Fix the truncated capacity disclaimer

**Problem.** On an iPhone 16 Pro at the default text size the closing sentence renders as `This planning estimate is not a guarantee. Actual capacity…` and is clipped to one line, while more than half the screen below it stays empty.

**Cause.** `Spacer(minLength: Spacing.section)` in [OnboardingScaffold.swift:34](../LocalPackages/CourierOnboarding/Sources/CourierUI/Scaffold/OnboardingScaffold.swift) wins the height distribution against the multi-line `Text` in [CapacitySummaryView.swift:41](../LocalPackages/CourierOnboarding/Sources/CourierUI/Views/CapacitySummaryView.swift), which then compresses to a single line.

**Why it matters.** This fails two release-readiness boxes at once: text must fit at large Dynamic Type, and the final screen must explain that the value is an estimate. The explanation is currently cut off mid-sentence.

**Acceptance.**

- The full disclaimer sentence is visible on the summary screen at the default text size.
- It remains visible at the largest non-accessibility Dynamic Type size.

**Verification.** Build and walk to the summary screen in a simulator, then `Scripts/verify.sh`.

---

## R2 — Make onboarding screens scroll at large Dynamic Type

**Problem.** `OnboardingScaffold` lays content out in a fixed-height `VStack` with no scrolling. The equipment screen for a bicycle already carries a title, a subtitle, four rows, and a footer button; at large Dynamic Type or on a small device that content has nowhere to go.

**Acceptance.**

- Scaffold content scrolls when it exceeds the available height.
- The footer action stays reachable on the smallest supported device at the largest non-accessibility text size.
- The footer does not float away from the bottom on screens whose content is short.

**Verification.** Check the welcome, equipment, and summary screens in a simulator at both extremes of the Dynamic Type slider, then `Scripts/verify.sh`.

---

## R3 — Cover `OnboardingCoordinator` with tests

**Problem.** [OnboardingCoordinator.swift](../LocalPackages/CourierOnboarding/Sources/CourierUI/OnboardingCoordinator.swift) has no tests at all, and it is the most stateful type in the repository: load identities, screen identities, stale-callback rejection, and cursor rewind after a system Back.

**Why it matters.** README advertises "cancellation and stale-result protection", and Block 4 of the Definition of Done claims that repeated and stale callbacks cannot advance the flow and that Back rewinds the domain cursor. Neither claim is currently verified by anything.

**Acceptance.** Tests drive the coordinator through the `NavigationRouter` seam with a fake router and cover:

- a completed load replaces the loading screen and installs the first step;
- a superseded load cannot replace the current state;
- a repeated callback from an already-finished screen does not advance the flow;
- a callback from a screen left behind by Back navigation does not advance the flow;
- a reported top-screen index rewinds the domain cursor to the visible screen;
- `stop()` prevents any in-flight load from installing a screen.

**Notes.** `AppNavigation` already provides a UIKit-free `NavigationScreen` on the host platform, so these tests need no simulator. Load `swift-testing-style` before writing them.

**Verification.** `Scripts/test.sh CourierOnboarding`, then `Scripts/verify.sh`.

---

## R4 — Repair the silent pass in `check-structure.sh`

**Problem.** [check-structure.sh:15](../Scripts/check-structure.sh) uses `if rg -n "$pattern" "$directory"; then`. When `rg` is not installed the command exits 127, the `if` reads that as "no match", and the script prints `Module boundaries: OK` and exits zero.

**Evidence.** On a machine without ripgrep the script emits three `rg: command not found` lines and still reports success.

**Why it matters.** This is a canonical command in `CLAUDE.md`, in the README, and in the allow list of `.claude/settings.json`. A green check that verifies nothing is worse than no check.

**Acceptance.**

- A missing search tool makes the script fail loudly instead of passing.
- The script reports violations on a tree that actually contains a forbidden import.
- The behavior does not depend on ripgrep being installed; `check-invariants.sh` already does the same job with `grep -rE`.

**Verification.** Run the script on the repository, then run it against a temporary tree containing `import CourierData` inside `CourierUI` and confirm a non-zero exit.

---

## R5 — Test round-down on a fractional capacity result

**Problem.** In [DeliveryCapacityTests.swift](../LocalPackages/CourierOnboarding/Tests/CourierOnboardingTests/Domain/DeliveryCapacityTests.swift) the chosen coefficients produce `20 × 2.5 × 1.2 × 1.1`, which is exactly 66. Rounding down never does anything, so the stated invariant that the estimate is rounded down exactly once is not verified.

**Why it matters.** The real bundled configuration produces `20 × 2.4 × 0.85 × 1.2 = 48.96 → 48`. That path has no test.

**Acceptance.**

- At least one case asserts a fractional intermediate result truncating downward rather than rounding to nearest.
- A case covers a result whose fractional part is above `.5`, so nearest-rounding would give a different answer and fail the test.

**Verification.** `Scripts/test.sh CourierOnboarding`.

---

## R6 — Make the weekly-hours parser tests assert exact values

**Problem.** `parsesCommonHourFormats` runs `"12"`, `"12.5"`, and `"12,5"` through one assertion pair, `value >= 12` and `value <= 12.5`. Every input passes without the test distinguishing 12 from 12.5, so the locale-separator behavior the test exists for is not actually checked.

**Acceptance.**

- Each input asserts its own exact expected `Decimal`.
- A case covers a locale whose decimal separator is a comma and one whose separator is a period.
- A case covers input containing more than one separator being rejected.

**Verification.** `Scripts/test.sh CourierOnboarding`.

---

## R7 — Remove the trap-on-duplicate-key from `ConfigMapper`

**Problem.** [ConfigMapper.swift:14](../LocalPackages/CourierOnboarding/Sources/CourierData/Mapping/ConfigMapper.swift), [:24](../LocalPackages/CourierOnboarding/Sources/CourierData/Mapping/ConfigMapper.swift) and [:27](../LocalPackages/CourierOnboarding/Sources/CourierData/Mapping/ConfigMapper.swift) build dictionaries with `Dictionary(uniqueKeysWithValues:)`, which traps on a duplicate key.

**Current reach.** Unreachable today, because each `init?(serverID:)` is an exact one-to-one switch.

**Why it matters anyway.** This sits in the one code path whose entire contract is that any failure returns the built-in definition. A trap cannot be caught by the surrounding `catch`. Adding a single server-ID alias later would silently convert a bad configuration into a crash.

**Acceptance.**

- No mapping path can trap on malformed configuration input.
- A duplicate or ambiguous mapping produces a `DataValidationError` and therefore the built-in fallback.
- A test constructs input that would previously have trapped and asserts the fallback instead.

**Verification.** `Scripts/test.sh CourierOnboarding`.

---

## R8 — Decide how unknown equipment items are handled

**Problem.** [ConfigMapper.swift:16](../LocalPackages/CourierOnboarding/Sources/CourierData/Mapping/ConfigMapper.swift) drops unrecognized equipment identifiers with `compactMap`. Because the transport-level map stays complete, `EquipmentConfiguration.init?` still succeeds and no fallback is triggered.

**Consequence.** A typo in `"protective_helmet"` in a remote configuration silently removes the helmet from a cyclist's required list, with no warning and no fallback.

**Context.** Decision D7 in [PLAN.md](PLAN.md) permits ignoring unknown IDs when completeness is not lost, so this is currently within the recorded decision. Equipment is the one area where the consequence is a safety requirement disappearing rather than an option being missing.

**Acceptance.** Pick one and record it, do not leave it implicit:

- either an unknown equipment identifier produces a `FlowWarning` that reaches the definition;
- or it fails mapping and falls back to the built-in definition.

Then:

- D7 in `PLAN.md` states the equipment exception explicitly, whichever way it is resolved;
- a test covers the chosen behavior.

**Verification.** `Scripts/test.sh CourierOnboarding`, then confirm `PLAN.md` and `CONFIGURATION.md` agree with the code.

---

## R9 — Back the two unverified INV-10 rules with tests

**Problem.** `check-invariants.sh` enforces the six product rules of INV-10 as literal source-text regular expressions. That catches deletion but not breakage: a cosmetic reformat fails the guard without a behavior change, and a behavioral regression can pass it.

**Gap.** Four of the six rules have a backing behavioral test. Two do not:

- `EquipmentConfiguration` must cover every transport mode;
- `CapacityConfiguration.areaMultipliers` must cover every service area — only the transport-multiplier variant is tested.

**Acceptance.**

- A test asserts `EquipmentConfiguration.init?` returns `nil` when a transport mode is missing, and also when a requirement list is empty or contains duplicates.
- A test asserts `CapacityConfiguration.init?` returns `nil` when a service area is missing.
- A test covers `WeeklyHoursBounds.init?` rejecting a non-positive minimum and an inverted range.

**Verification.** `Scripts/test.sh CourierOnboarding` and `Scripts/check-invariants.sh`.

---

## R10 — Cover unsupported versions and dropped-step warnings

**Problem.** Only the "not JSON" failure path is tested. These behaviors have no coverage:

- a `version` that does not match `Contract.supportedVersion` falling back atomically;
- `FlowMapper` emitting `FlowWarning.droppedUnknownStep` for an unrecognized step type;
- a step whose options are all unrecognized being dropped;
- a step whose options are *partially* unrecognized keeping the recognized subset silently;
- five of the seven `FlowValidationError` cases, of which only `unsatisfiedRequirement` is asserted specifically.

**Acceptance.** Each behavior above has a test at the narrowest useful boundary — mapper tests for mapping, validator tests for validation, repository tests for the fallback.

**Verification.** `Scripts/test.sh CourierOnboarding`.

---

## R11 — Handle singular copy on the summary screen

**Problem.** [CapacitySummaryView.swift:38](../LocalPackages/CourierOnboarding/Sources/CourierUI/Views/CapacitySummaryView.swift) renders `"\(count) items ready"` and [line 33](../LocalPackages/CourierOnboarding/Sources/CourierUI/Views/CapacitySummaryView.swift) renders `"\(stops) stops"`.

**Reach.** The bundled configuration never produces one item or one stop, but both values are configuration-driven, so a server configuration with a single required item shows `1 items ready`.

**Note.** This is an English copy defect, not localization. String Catalog localization stays deferred under TD3.

**Acceptance.** Both strings read correctly for a count of one, and the rule lives in the presentation layer rather than in the view body.

**Verification.** `Scripts/verify.sh`.

---

## R12 — Tighten weekly-hours input ownership and keyboard

**Problem.** Two issues on the availability screen:

- [WeeklyHoursViewModel.swift:8](../LocalPackages/CourierOnboarding/Sources/CourierUI/ViewModels/WeeklyHoursViewModel.swift) exposes `public var input` while `inputChanged(_:)` is the intended mutator; a direct write bypasses the error reset.
- The field accepts digits and one separator but opens the default alphabetic keyboard, because `FormField` sets no keyboard type.

**Acceptance.**

- `input` cannot be written from outside the view model.
- The hours field presents a decimal keypad.
- `FormField` stays a general design-system component: the keyboard type is a parameter with a sensible default, not a hardcoded courier-specific choice.

**Verification.** Type into the field in a simulator, then `Scripts/verify.sh`.

---

## R13 — Remove the unused router and coordinator seams

**Problem.** `NavigationRouter.pop()` is never called in production code — only by the test fake that implements it. `Coordinator` declares only `start()`, yet both `OnboardingCoordinator` and `RootCoordinator` implement `stop()`.

**Acceptance.** Resolve both deliberately rather than by deletion reflex:

- either `pop()` is removed from the protocol, or the code that needs it exists;
- `stop()` is either part of the `Coordinator` contract or documented as a concrete-type detail.
- `docs/TYPE-GRAPH.md` matches whatever is decided.

**Verification.** `Scripts/verify.sh`.

**Resolved.** Both seams were kept and given real callers rather than removed. `NavigationRouter` gained `popToRoot()` alongside `pop()`, and a screen now asks for backward movement with an `OnboardingNavigationRequest` that the coordinator performs: the equipment screen offers "Change transport" (`pop`) and the summary offers "Start over" (`popToRoot`). `stop()` joined the `Coordinator` protocol next to `start()`. Recorded in D3 of `PLAN.md`, in the navigation section of `ARCHITECTURE.md`, and in `TYPE-GRAPH.md`.

**Resolved.** `Int.counted(singular:plural:)` in `CourierUI/Formatting` builds both strings; the summary view calls it for stops and for confirmed items.

---

## R14 — Align the choice checkmark tint with the equipment screen

**Problem.** `EquipmentReadinessView` tints its confirmation mark with `Color.accentColor`; `ChoiceView` leaves the mark untinted, so it renders black. The transport and equipment screens sit next to each other in the flow and use two different selection visuals.

**Acceptance.** Selection state looks the same on every screen that expresses it, and the shared appearance lives in one place rather than being repeated per screen.

**Verification.** Compare the transport and equipment screens in a simulator.

---

## R15 — Fix the README dependency graph and the empty directory

**Problem.** Two leftovers:

- the ASCII graph at [README.md:45](../README.md) draws `AppNavigation` and `DesignSystem` as though they feed into `CourierDomain`; the correct graph is already in [ARCHITECTURE.md](ARCHITECTURE.md);
- `LocalPackages/CourierOnboarding/Sources/CourierUI/Coordination/` is an empty directory left over from the file reorganization, which contradicts the statement that feature coordination stays at the target root.

**Acceptance.** The README graph matches the architecture document, and no empty source directory remains.

**Verification.** `Scripts/verify.sh`.

---

## R16 — Extract the duplicated equipment fixture in tests

**Problem.** A private `makeEquipmentConfiguration()` is copied verbatim into both `DeliveryCapacityTests` and `OnboardingFlowTests`.

**Boundary.** The plan deliberately excludes a shared test-support *package*; a private helper file inside the single existing test target is not that, and it is what keeps a growing suite from drifting.

**Acceptance.** One fixture helper serves both suites, lives beside the tests it supports, and stays internal to the test target.

**Verification.** `Scripts/test.sh CourierOnboarding`.

---

## R17 — Give Finish setup a destination instead of a dead screen

**Problem.** Finish setup on the summary reached `RootCoordinator`, which only logged a line. The coordinator had already deactivated the summary, so Start over stopped responding as well and the courier was left on a screen with two inert buttons. No test pressed Finish setup.

**Resolution.** Decision [D16](PLAN.md#d16--completion-screen): a completion screen replaces the stack, states the estimate, and offers Plan another week, which restarts the loaded flow with no answers. Six coordinator tests and three scenarios pin it, and a mutation that removes the screen fails `testFinishingSetupShowsTheCompletedPlan`.

**Verification.** `Scripts/test.sh CourierOnboarding`, `Scripts/uitest.sh`.

---

## R18 — Close the chained and wrapped forms the permission rules miss

**Problem.** The deny list matched the start of a command, so `git status && git commit`, `bash -c 'git push'`, `git -C . commit`, and `cat .env` all passed it, while the README said commits, network fetches, and secret reads were denied. `WebFetch` was not denied at all.

**Resolution.** Decision [D18](PLAN.md#d18--agent-guardrails-are-programs-with-tests): `guard-bash.py` on `PreToolUse` refuses nine classes of command anywhere in a chain, `WebFetch` and `WebSearch` are denied, and the documentation now calls the result defence in depth rather than a sandbox.

**Verification.** `python3 -I .claude/hooks/guard-bash.py --self-test`.

---

## R19 — Make the "hooks are self-tested" checkbox true

**Problem.** Block 6 of the Definition of Done checked "hook scripts and invariant scripts are executable and self-tested", but only the invariant script had a self-test.

**Resolution.** `Scripts/test-hooks.sh` drives every hook with the payload Claude Code sends and runs first in `Scripts/verify.sh`.

**Verification.** `Scripts/test-hooks.sh`, and a mutation of any blocking exit makes it fail.

---

## R20 — Stop the lint hook from passing silently without SwiftLint

**Problem.** `swiftlint-changed-file.sh` exited 0 when SwiftLint was missing, so the per-edit gate vanished without a word on a machine without it.

**Resolution.** The hook now tells the agent that the file was not linted and how to install SwiftLint, without blocking the edit.

**Verification.** `Scripts/test-hooks.sh`, which runs the hook with SwiftLint removed from `PATH`.

---

## R21 — Assert results, not presence, and cover every step's rule end to end

**Problem.** The end-to-end suite checked that an estimate was non-empty rather than what it was, never pressed Finish setup, never checked that the service-area step withholds Continue, and tested the weekly-hours lower bound only.

**Resolution.** Fifteen scenarios assert exact estimates with their arithmetic, cover Finish setup and Plan another week, the service-area rule, the upper bound with a fractional value, and the difference between Start over and Plan another week. The large-text walkthrough reaches the completion screen.

**Verification.** `Scripts/uitest.sh`.

---

## R22 — Prove configuration rules on screen, not only in unit tests

**Problem.** Reordering, fallback, and configured bounds were proved only below the user interface, because the app had no way to receive another configuration in a test run.

**Resolution.** Decision [D17](PLAN.md#d17--configuration-override-for-automation): a debug-only `EnvironmentOverrideResourceLoader`, JSON fixtures in `RouteReadyUITests/Fixtures`, and three scenarios. The fallback scenario pairs a broken flow with a valid narrow configuration, so passing proves the valid section was discarded too rather than that the fixture was ignored.

**Verification.** `Scripts/test.sh`, `Scripts/uitest.sh`.

---

## R23 — Give end-to-end tests their own skill and writer agent

**Problem.** The layering rules for `RouteReadyUITests` lived in the `spm-scaffold` skill, which is loaded for package manifests, and `swift-test-writer` covered both frameworks.

**Resolution.** The `ui-testing` skill and the `ui-test-writer` agent; `spm-scaffold` keeps only the target facts, and `swift-test-writer` writes package tests only.

**Verification.** Read `.claude/skills/ui-testing/SKILL.md` against `RouteReadyUITests`.

---

## R24 — Describe the reviewer with Bash honestly, and align the commit formats

**Problem.** `architecture-guard` was described as read-only while holding Bash, and `/finish-block` printed a subject-only commit command while `/fix-review` printed the ANSI-C form with a body.

**Resolution.** The agent and `AI-WORKFLOW.md` say what its Bash is for and that the limit is instructional; both commands print one `-m` with an ANSI-C string.

**Verification.** Read `.claude/agents/architecture-guard.md` and `.claude/commands/finish-block.md`.

---

## R25 — Map every product behavior to the tests that prove it

**Problem.** The test strategy listed risks, but no document said which test proved which behavior, so a gap could only be found by reading every suite.

**Resolution.** [TESTING.md](TESTING.md) gives every product behavior an ID, B1 to B19, and names its package tests and end-to-end scenarios. A port of the app to another platform adds its own column.

**Verification.** Read [TESTING.md](TESTING.md#2-behavior-coverage) against the suites.
