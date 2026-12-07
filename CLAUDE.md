# CLAUDE.md — RouteReady

RouteReady is a six-screen, configuration-driven iOS onboarding flow for independent couriers. It creates an operating estimate from transport, required equipment, service area, and weekly availability.

## Language policy

All code, comments, identifiers, documentation, and commit messages are written in English.

## Document map

| Document | Purpose |
|---|---|
| [README.md](README.md) | Entry point: what the repository proves, the AI infrastructure, verification, architecture, and run commands |
| [docs/README.md](docs/README.md) | Documentation index: which document answers which question |
| [docs/PLAN.md](docs/PLAN.md) | Recorded technical decisions, work blocks, deferred work, and product assumptions |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Package boundaries, runtime flow, and the engineering constitution |
| [docs/CONFIGURATION.md](docs/CONFIGURATION.md) | Flow and product configuration contracts |
| [docs/TYPE-GRAPH.md](docs/TYPE-GRAPH.md) | Type ownership by target and deliberately excluded abstractions |
| [docs/DEFINITION-OF-DONE.md](docs/DEFINITION-OF-DONE.md) | Global and per-block acceptance criteria |
| [docs/REVIEW-TODO.md](docs/REVIEW-TODO.md) | Open review findings with acceptance criteria, driven by `/fix-review` |
| [docs/AI-WORKFLOW.md](docs/AI-WORKFLOW.md) | How instructions, skills, agents, commands, hooks, permissions, and scripts fit together |

## Product constraints

- SwiftUI owns screen layout; UIKit owns navigation through `UINavigationController` and hosted SwiftUI screens.
- The flow is configuration-driven, but configuration must satisfy client-owned step contracts.
- Welcome is first, the capacity summary is last, and equipment readiness follows transport selection.
- Changing transport clears equipment readiness because the required set may change.
- Flow and product configuration become one validated `OnboardingDefinition`; any failure replaces the whole definition with built-in values.
- The result is a planning estimate in weekly stops, not a financial promise or dispatch commitment.
- There is no authentication, live networking, persistence, mapping, background location, or production forecasting in the current scope.

## Fixed technical frame

- Swift 6, iOS 18+, and macOS 15 host-test declarations.
- Three local SwiftPM packages and six production targets.
- Dependency direction: `CourierUI -> CourierDomain <- CourierData`.
- `CourierUI` may also use `AppNavigation` and `DesignSystem`; `AppComposition` is the only concrete assembly point.
- The app target imports `AppComposition` and UIKit only.
- Manual dependency injection; no service locator or DI framework.
- Versioned DTOs and wire-ID mapping live in `CourierData`.
- Domain quantities and capacity coefficients use `Decimal` until the final whole-stop result.
- Swift Testing for package tests and SwiftLint for static style checks.
- No third-party runtime or package dependencies.

## Canonical commands

Use repository scripts rather than hand-written build commands:

| Command | Purpose |
|---|---|
| `Scripts/lint.sh` | Strict SwiftLint; add `--fix` for autocorrection |
| `Scripts/test.sh` | Test all packages |
| `Scripts/test.sh --app` | Test all packages and build the iOS app |
| `Scripts/test.sh --uikit` | Test all packages and run the UIKit adapter tests on a simulator |
| `Scripts/check-structure.sh` | Fast import-boundary check |
| `Scripts/check-invariants.sh` | Architecture and product-contract guard |
| `Scripts/check-invariants.sh --self-test` | Prove that the guard detects each violation class |
| `Scripts/verify.sh` | Self-test, invariants, lint, package tests, UIKit adapter tests, and iOS build |
| `Scripts/uitest.sh` | End-to-end onboarding suite on a simulator; a release gate at about two minutes |

## Engineering constitution

1. Dependencies follow the target graph and do not cycle.
2. `CourierDomain` contains no UI framework, Observation, networking implementation, or project-target dependency.
3. `CourierUI` never imports `CourierData` or `AppComposition`.
4. The app target contains lifecycle code only and does not import feature modules directly.
5. View models do not own navigation, a coordinator, `OnboardingFlow`, `OnboardingSession`, or a repository.
6. Flow progression is synchronous and platform-independent.
7. Raw wire identifiers remain inside `CourierData` and its resources.
8. Domain quantities are validated value objects and use `Decimal` where fractional input is possible.
9. Public domain values declare `Sendable` explicitly wherever possible.
10. The client enforces transport-to-equipment and complete-summary prerequisites; a transport change invalidates stale equipment readiness.
11. No third-party package dependencies are introduced silently.

## Process rules

1. Read the relevant recorded decisions in `docs/PLAN.md` before making a non-trivial implementation choice.
2. Load the relevant project skill before changing Swift types, tests, or package structure.
3. Keep architecture, configuration, type-ownership, and workflow documentation synchronized with code.
4. Run the narrowest relevant tests while editing and `Scripts/verify.sh` before declaring a work block complete.
5. Never suppress an invariant without placing `invariant:allow` on the exact line and documenting the reason in review.
6. Never run `git commit` or `git push`. Show the user a ready-to-paste command instead.
7. Commit messages contain no AI attribution or co-author footer.

## Claude workspace

- Commands: `/status`, `/next-block`, `/start-block N`, `/check-dod N`, `/check-invariants`, `/finish-block N`, and `/fix-review R3` or `/fix-review all`.
- Agents: `architecture-guard`, `decision-auditor`, and `swift-test-writer`.
- Skills: `architecture-rules`, `spm-scaffold`, and `swift-testing-style`.
- Post-edit hook: autocorrect and strictly lint an edited Swift file.
- Stop hook: run the cross-file invariant guard before a task ends.
- Permissions: commits, pushes, destructive Git operations, privilege escalation, network fetches, and secret reads are denied in `.claude/settings.json`.
