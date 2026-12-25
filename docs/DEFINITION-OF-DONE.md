# Definition of Done

## Global criteria

- [ ] Code, comments, identifiers, documentation, and commit messages are in English.
- [ ] `Scripts/verify.sh` exits successfully.
- [ ] README test counts match `verify.sh`.
- [ ] The accessibility audit passes on every screen.
- [ ] A changed screen is checked in all four arrangements: a phone, an iPhone SE, an iPad in both orientations, and an iPhone Duo closed, partly folded, and open.
- [ ] Architecture invariants and product-flow dependencies hold.
- [ ] Changed behavior has tests at the narrowest useful boundary.
- [ ] Documentation reflects changed contracts, decisions, and deferred work.
- [ ] No secrets, local user state, build output, or third-party dependency appears unintentionally.
- [ ] AI tooling has not committed or pushed; the user receives the command.

## Block 0 — Repository foundation

- [ ] The shared `RouteReady` scheme builds for an iOS simulator.
- [ ] SwiftLint configuration and canonical verification scripts are tracked.
- [ ] macOS, Xcode, SwiftPM, local Claude settings, secrets, and temporary files are ignored.

## Block 1 — Application toolkit

- [ ] `AppNavigation` defines the router and coordinator seams.
- [ ] UIKit navigation reports the visible stack index after system Back navigation.
- [ ] `DesignSystem` is its own package, holds every style value once, and its tests pin them.
- [ ] Navigation behavior is covered without requiring a simulator.
- [ ] The UIKit router adapter and its navigation observer are covered on a simulator through `Scripts/test.sh --uikit`.

## Block 2 — Courier domain

- [ ] Domain types are platform-independent, validated, and explicitly `Sendable` where possible.
- [ ] A flow has unique IDs, one summary at the end, and references only to earlier steps.
- [ ] Answers are kept by step ID and never cleared, and the path decides which of them are used.
- [ ] A typed number follows the limits and the precision of its step.
- [ ] The estimate uses `Decimal` and rounds down once.

## Block 3 — Data mapping

- [ ] DTOs and raw IDs are private to `CourierData`.
- [ ] Every example of `server-driven-app-contracts` gives its expected result.
- [ ] A flow is used as a whole; any failure to load or read it gives the built-in flow.
- [ ] A required step the app cannot show gives the request to update, and an optional one is skipped and logged.
- [ ] Bundled and failure paths are covered by tests.

## Block 4 — User interface

- [ ] SwiftUI screens are hosted by UIKit navigation.
- [ ] View models do not know about the coordinator, a flow, its progress, a repository, or the router.
- [ ] User input errors remain typed until the UI maps them into copy.
- [ ] Repeated and stale callbacks cannot advance the active flow.
- [ ] System Back rewinds the flow to the visible screen, also past a skipped step.

## Block 5 — Equipment

- [ ] The flow has an equipment step for every transport, each with its own condition.
- [ ] Continue is unavailable until as many items are confirmed as the flow asks for.
- [ ] The equipment confirmed for a transport is there again after changing to another and back.
- [ ] Tests cover incomplete confirmation and transport changes.

## Block 6 — Composition and workflow

- [ ] The app target imports only UIKit and `AppComposition`.
- [ ] Composition loads the real bundled flow in a test.
- [ ] README, architecture, configuration, plan, and type graph agree with the code.
- [ ] `AGENTS.md`, `CLAUDE.md`, skills, agents, commands, hooks, settings, and AI workflow documentation are tracked.
- [ ] Hook scripts and invariant scripts are executable and self-tested.

## Block 7 — Completion and release hardening

- [ ] An accepted plan replaces the stack with a completion screen that states the estimate and offers no way back.
- [ ] Plan another week starts at the first step with no answers, once per tap, and not after the coordinator stops.
- [ ] Start over keeps every answer, and both meanings are pinned by package and end-to-end tests.
- [ ] A debug build accepts a flow from the launch environment; a release build compiles that path out.
- [ ] End-to-end scenarios prove reordering, fallback, configured bounds, and exact estimates through fixtures.
- [ ] Every product behavior in `docs/TESTING.md` names the tests that prove it.
- [ ] `guard-bash.py` refuses chained and wrapped forms of every forbidden command, and `Scripts/test-hooks.sh` proves every hook inside `Scripts/verify.sh`.

## Release-readiness check

- [ ] The CI workflow is green on the commit to be tagged, and `CHANGELOG.md` has a section for the version.
- [ ] `Scripts/uitest.sh` passes, covering all six steps and the completion screen, Back navigation, Start over, Plan another week, changing transport, rejected availability in both directions, flow fixtures, the request to update, exact estimates, an accessibility text-size walkthrough, and the accessibility audit.
- [ ] Visually confirm no label is truncated at large Dynamic Type sizes; the audit flags clipped text and missing Dynamic Type support, but a label can still be drawn truncated.
- [ ] Confirm the summary explains that the capacity value is an estimate, and the completion screen that nothing is stored.
- [ ] Confirm the test and scenario counts in `README.md` and `docs/TESTING.md` match the last runs.
- [ ] Run a case-insensitive repository audit for obsolete names and unrelated product concepts.
- [ ] Review `git diff` and provide the final commit command without executing it.
