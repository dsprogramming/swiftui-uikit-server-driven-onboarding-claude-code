# RouteReady

> **A demo project.** RouteReady is a small, self-contained iOS app written to show how I structure a feature — architecture, boundaries, testing, and tooling — on a problem that is realistic but deliberately narrow. It is not a shipping product, and it is not connected to any real courier service.

RouteReady is a six-screen onboarding flow for independent couriers. It asks how you travel, what equipment you carry, where you work, and how many hours a week you are available — and turns that into an estimated number of delivery stops per week.

**Swift 6 · iOS 18+ · SwiftUI + UIKit navigation · 3 local SwiftPM packages · 51 package tests + 8 end-to-end · zero third-party dependencies**

---

## Why this project exists

A to-do list or a networking sample does not show much. This one is built around a problem with real structural tension, so the interesting decisions actually have to be made:

- **The flow is driven by configuration, but the product rules are not negotiable.** A server can reorder steps and change options; it cannot remove the rule that equipment readiness needs a transport mode first.
- **Two UI frameworks have to cooperate.** SwiftUI owns screen content, UIKit owns the navigation stack — the arrangement most real iOS codebases are actually in.
- **Loading can fail halfway.** A configuration that is partly valid is more dangerous than one that is entirely broken, so the app has to decide what "safe" means.
- **The output is a number a person will act on.** That makes rounding, units, and honest wording a correctness concern, not a cosmetic one.

Everything below exists to serve those four points.

---

## What it does

| Step | Purpose |
|---|---|
| Welcome | Explains the planning flow and its privacy boundaries |
| Transport | Bicycle, scooter, or car |
| Equipment readiness | Confirms the essentials for the chosen transport |
| Service area | City center, residential, or mixed |
| Weekly availability | Expected active delivery hours |
| Plan | Estimated delivery stops per week |

The estimate is deliberately operational rather than financial:

```text
weekly stops = hours × base stops/hour × transport factor × area factor
```

All coefficients come from configuration. The arithmetic runs in `Decimal` and is rounded down to a whole stop exactly once, at the very end. The result is presented as a planning estimate, never as a promise of available work or earnings.

---

## What it demonstrates

### Configuration-driven, without handing the product over to the server

`flow.json` and `config.json` stand in for a remote response. They control step order, available options, input bounds, and capacity coefficients.

What they **cannot** do is break the product. A validator enforces client-owned contracts before the flow ever runs: Welcome stays first, the plan stays last, every step ID is unique, each supported step kind appears once, and every step's `requires`/`produces` prerequisites are satisfiable in the order given. Equipment readiness requires a selected transport; the final plan requires all four answers.

The point is the separation: **configuration decides presentation and tuning, the client decides what a valid flow is.**

### Atomic fallback instead of partial state

Flow and product configuration load concurrently, but they are published as a single validated `OnboardingDefinition`. If either resource is missing, unreadable, on an unsupported version, or fails mapping, the *whole* definition is replaced by a compiled-in fallback that cannot fail.

There is no code path that mixes a valid flow with a broken config. Half-applied configuration is the bug this design exists to make impossible.

### UIKit navigation with SwiftUI screens

`UINavigationController` owns the stack; every screen is a SwiftUI view in a `UIHostingController`.

Screens never push or pop themselves. They report an outcome or a navigation request through a closure, and `OnboardingCoordinator` decides what happens — including the full stack vocabulary: `setRoot`, `push`, `pop`, and `popToRoot`. The equipment screen offers *Change transport* (pop) and the summary offers *Start over* (pop to root).

The payoff is that a system Back gesture and a programmatic pop converge on one path: the navigation adapter reports the newly visible stack index, and the domain cursor rewinds to match it. One mechanism, not two.

### Async work that cannot be overtaken by its own past

Every configuration load and every built screen gets a local identity. Only the currently active identity may install a screen or advance the flow.

That makes three classes of bug structurally impossible rather than defended against ad hoc: a superseded load replacing newer state, a double-tap advancing two steps, and a callback arriving from a screen the user has already navigated away from.

### Typed domain identity

Wire strings such as `"protective_helmet"` exist only inside `CourierData` and its resources. They are mapped into closed Swift enums at the boundary, and an architecture check fails if one leaks into the domain or the UI.

Equipment mapping is strict on purpose: an unrecognized equipment ID fails mapping and triggers the fallback, rather than being silently dropped. Quietly removing a safety item a courier is meant to confirm is worse than showing the built-in defaults.

### Tests where the risk is

57 tests across the three packages, run with **Swift Testing** — no BDD layer, no empty `Given`/`When`/`Then` wrappers.

The packages also declare macOS, so 51 of them — the domain, configuration, coordinator, and navigation-seam tests — run on the host with `swift test` and need no simulator. Coverage percentage is not a target; the priorities are flow validation, transport-change invalidation, parsing boundaries, atomic fallback, single round-down, and coordinator staleness.

The remaining six cover `UIKitNavigationRouter` and its navigation observer, which exist only where UIKit does. They sit behind `#if canImport(UIKit)` in the same test target and run against a simulator through `Scripts/test.sh --uikit`, which `Scripts/verify.sh` includes. Testing the seam with a fake proves the protocol; it cannot prove that the adapter installs its delegate, keeps it alive against a weak reference, or reports the right stack index.

Above them sit eight end-to-end scenarios in `RouteReadyUITests`, the one place where XCTest is still required because Swift Testing does not cover UI automation. They run separately through `Scripts/uitest.sh`, take about two minutes, and are written in a step vocabulary so a scenario states what a courier does rather than which element is tapped.

### An architecture that is checked, not just documented

`Scripts/check-invariants.sh` enforces eleven invariants as executable rules — import direction, a platform-free domain, view models that never own navigation or a repository, wire strings staying in the data layer, `Decimal` for fractional quantities, and the product prerequisites above.

It ships with `--self-test`, which builds a deliberately broken tree and asserts that every rule actually fires. A guard nobody has tested is a green light that means nothing.

---

## Architecture

```text
RouteReady app ─▶ AppComposition ─▶ all concrete modules

CourierUI ─────▶ CourierDomain ◀───── CourierData
     │
     ├─────────▶ AppNavigation
     └─────────▶ DesignSystem
```

Three local SwiftPM packages, six production targets:

| Package | Targets | Responsibility |
|---|---|---|
| `CourierOnboarding` | `CourierDomain` | Validated value types, flow contracts, and use cases. No UIKit, SwiftUI, Observation, or networking. |
| | `CourierData` | Versioned DTOs, wire-ID mapping, resource loading, and the atomic fallback. |
| | `CourierUI` | SwiftUI screens, Observation view models, and the onboarding coordinator. |
| `AppToolkit` | `AppNavigation` | The router and coordinator seams plus the `UINavigationController` adapter. |
| | `DesignSystem` | Reusable presentation primitives. SwiftUI only. |
| `AppComposition` | `AppComposition` | The single place where concrete types are wired together. |

The direction is `CourierUI → CourierDomain ← CourierData`, and it is enforced by the package graph itself: `CourierUI` cannot import `CourierData` because the manifest does not give it access. The app target imports `AppComposition` and UIKit, nothing else.

Dependency injection is manual — initializer parameters and closures. No container, no service locator, no framework. At this size, one composition root is easier to read and to test than any indirection would be.

See [ARCHITECTURE.md](docs/ARCHITECTURE.md) for the runtime flow and [TYPE-GRAPH.md](docs/TYPE-GRAPH.md) for type ownership.

---

## Running it

```bash
open RouteReady.xcodeproj
```

Select the shared `RouteReady` scheme and an iOS 18+ simulator.

| Command | What it does |
|---|---|
| `Scripts/test.sh` | Tests all three packages on the host |
| `Scripts/test.sh --app` | The above, plus an iOS app build |
| `Scripts/test.sh --uikit` | The above, plus the UIKit adapter tests on a simulator |
| `Scripts/check-structure.sh` | Fast import-boundary check |
| `Scripts/check-invariants.sh` | Full architecture and product-contract guard |
| `Scripts/check-invariants.sh --self-test` | Proves the guard detects every violation class |
| `Scripts/lint.sh` | Strict SwiftLint (`--fix` to autocorrect) |
| `Scripts/verify.sh` | Everything above, in order — the gate before any work is called done |
| `Scripts/uitest.sh` | The end-to-end onboarding suite on a simulator — a release gate, about two minutes |

SwiftLint is needed only by `Scripts/lint.sh` and `Scripts/verify.sh`; the app builds without it.

---

## Deliberately out of scope

Left out on purpose, so the parts that are here can be shown properly:

authentication · live networking · persistence and state restoration · dispatching · maps and background location · analytics · localization · production forecasting

Each has a recorded revisit trigger in [PLAN.md](docs/PLAN.md) and a boundary it would slot into without touching the onboarding domain. The absent abstractions are listed explicitly rather than left implicit — a generic HTTP stack, a DI container, and a reducer framework are missing because the project does not need them yet, not because they were forgotten.

---

## Repository layout

```text
RouteReady.xcodeproj/             Xcode project and shared app scheme
RouteReady/                       Application lifecycle and assets
LocalPackages/AppToolkit/         Navigation and design-system modules
LocalPackages/CourierOnboarding/  Courier feature package
  Sources/CourierDomain/          Models, flow, and use cases
  Sources/CourierData/            Loading, mapping, and repository implementation
  Sources/CourierUI/              Views, view models, presentation, and coordination
  Tests/CourierOnboardingTests/   Domain, data, and UI tests
LocalPackages/AppComposition/     Dependency assembly and integration test
RouteReadyUITests/                End-to-end suite: scenarios, steps, pages, and base
Scripts/                          Local quality commands
docs/                             Architecture, configuration, and decision records
.claude/                          Shared Claude Code workflow and enforcement
CLAUDE.md                         Always-on repository instructions for Claude Code
```

---

## Documentation

| Document | Contents |
|---|---|
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Package boundaries, runtime flow, and the engineering constitution |
| [PLAN.md](docs/PLAN.md) | Recorded decisions, work blocks, deferred work, and product assumptions |
| [CONFIGURATION.md](docs/CONFIGURATION.md) | Flow and product configuration contracts |
| [TYPE-GRAPH.md](docs/TYPE-GRAPH.md) | Type ownership by target and deliberately excluded abstractions |
| [DEFINITION-OF-DONE.md](docs/DEFINITION-OF-DONE.md) | Global and per-block acceptance criteria |
| [REVIEW-TODO.md](docs/REVIEW-TODO.md) | Review findings tracked as runnable follow-up tasks |
| [AI-WORKFLOW.md](docs/AI-WORKFLOW.md) | How the checked-in AI tooling fits together |

Decisions are recorded with their reasoning, so a later change can disagree with an earlier trade-off on purpose instead of by accident.

---

## AI-assisted development workflow

The AI tooling for this repository is checked in rather than left in a chat history, so the rules survive the conversation that produced them.

| Layer | Purpose |
|---|---|
| `CLAUDE.md` | Always-on project contract, module graph, invariants, and Git policy |
| `.claude/skills/` | Architecture, Swift Testing, and SwiftPM instructions loaded before relevant edits |
| `.claude/agents/` | Architecture and decision reviewers plus a test-writing agent |
| `.claude/commands/` | Repeatable status, work-block, invariant, and Definition-of-Done workflows |
| `.claude/hooks/` | Per-file SwiftLint on edit and an architecture check before a task ends |
| `.claude/settings.json` | Permissions that deny commits, pushes, destructive Git operations, and secret reads |

**The app itself contains no AI runtime, model dependency, or API key.** These files configure development tooling only. See [AI-WORKFLOW.md](docs/AI-WORKFLOW.md).

---

## License

[MIT](LICENSE).
