# RouteReady

RouteReady is a configuration-driven iOS onboarding app for independent couriers. It builds a simple weekly operating plan from transport mode, required equipment, preferred service area, and weekly availability.

The bundled configuration is a stand-in for a remote response. It controls step order, available options, input limits, and delivery-capacity coefficients without putting server vocabulary into the domain layer.

## Product flow

| Step | Purpose |
|---|---|
| Welcome | Explains the planning flow and its privacy boundaries |
| Transport | Chooses bicycle, scooter, or car |
| Equipment readiness | Confirms the transport-specific essentials |
| Service area | Chooses city center, residential neighborhoods, or a mixed area |
| Weekly availability | Captures expected active delivery hours |
| Plan | Shows an estimated number of delivery stops per week |

The server may reorder steps only while their prerequisites remain satisfied. Equipment readiness requires a selected transport, and the completed plan requires transport, equipment confirmation, service area, and weekly availability. Validation also keeps Welcome first, keeps the plan last, and rejects duplicate or incomplete flows.

The estimate is intentionally operational rather than financial:

```text
weekly stops = hours × base stops/hour × transport factor × area factor
```

The result is rounded down to a whole stop and clearly presented as a planning estimate.

## Technology

- Swift 6 and iOS 18+
- SwiftUI screens hosted in a UIKit navigation controller
- Observation-based view models
- Async configuration loading with cancellation and stale-result protection
- Versioned JSON DTOs, explicit mapping, domain validation, and an atomic built-in fallback
- Swift Testing for domain, configuration, view-model, navigation, and composition behavior
- No third-party runtime dependencies

## Architecture

```text
RouteReady app
    └── AppComposition
          ├── CourierUI ────────┐
          ├── CourierData ──────┼──▶ CourierDomain
          └── AppNavigation     │
                               └── DesignSystem
```

The local packages are:

- `CourierOnboarding`: `CourierDomain`, `CourierData`, and `CourierUI`
- `AppToolkit`: small navigation and design-system modules
- `AppComposition`: the concrete dependency graph and application coordinator

`CourierDomain` is platform-independent. `CourierData` owns wire formats and resource loading. `CourierUI` owns screens, view models, and flow coordination. See [Architecture](docs/ARCHITECTURE.md) and [Configuration](docs/CONFIGURATION.md) for details.

## Run

Open the project in Xcode:

```bash
open RouteReady.xcodeproj
```

Select the shared `RouteReady` scheme and an iOS 18+ simulator.

Run package tests:

```bash
Scripts/test.sh
```

Run tests and build the iOS app:

```bash
Scripts/test.sh --app
```

Run the complete local verification pipeline:

```bash
Scripts/verify.sh
```

SwiftLint is optional for building the app and required only by `Scripts/lint.sh` and `Scripts/verify.sh`.

## AI-assisted development workflow

The repository includes a checked-in Claude Code workspace rather than relying on conversational memory.

| Layer | Purpose |
|---|---|
| `CLAUDE.md` | Always-on project contract, module graph, invariants, and Git policy |
| `.claude/skills/` | Focused architecture, Swift Testing, and SwiftPM instructions loaded before relevant edits |
| `.claude/agents/` | Architecture and decision reviewers plus a Swift test-writing agent |
| `.claude/commands/` | Repeatable status, work-block, invariant, and Definition-of-Done workflows |
| `.claude/hooks/` | Automatic per-file SwiftLint and stop-time architecture checks |
| `.claude/settings.json` | Hook wiring and permissions that deny commits, pushes, destructive Git operations, and secret reads |
| `Scripts/check-invariants.sh` | Deterministic checks for project boundaries and product-flow guarantees |

The application itself has no AI runtime, model dependency, or API key. These files configure development tooling only. See [AI workflow](docs/AI-WORKFLOW.md).

## Repository layout

```text
RouteReady.xcodeproj/             Xcode project and shared app scheme
RouteReady/                       Application lifecycle and assets
LocalPackages/AppToolkit/         Navigation and reusable UI components
LocalPackages/CourierOnboarding/  Courier feature package
  Sources/CourierDomain/          Models, flow, and use cases
  Sources/CourierData/            Loading, mapping, and repository implementation
  Sources/CourierUI/              Views, view models, presentation, and coordination
  Tests/CourierOnboardingTests/   Domain, data, and UI tests
LocalPackages/AppComposition/     Dependency assembly and integration test
Scripts/                          Local quality commands
docs/                             Architecture and configuration reference
.claude/                          Shared Claude Code workflow and enforcement
CLAUDE.md                         Always-on repository instructions for Claude Code
```

## Scope

The repository demonstrates onboarding composition and local configuration handling. It does not include authentication, live networking, persistence, dispatching, navigation maps, background location, or production forecasting. Each can be added behind an explicit boundary without changing the onboarding domain.
