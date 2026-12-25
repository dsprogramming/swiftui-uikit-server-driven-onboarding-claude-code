---
name: architecture-rules
description: Load before creating or moving a Swift type, changing imports, or altering a RouteReady package boundary.
---

# RouteReady architecture rules

Full rationale: `AGENTS.md`, `docs/ARCHITECTURE.md`, and `docs/TYPE-GRAPH.md`.

## Allowed imports

| Target | May import | Must not import |
|---|---|---|
| `DesignSystem` | SwiftUI | UIKit and project feature targets |
| `AppNavigation` | UIKit, Foundation | feature, data, design-system, and composition targets |
| `CourierDomain` | Foundation value types, Swift standard library | UIKit, SwiftUI, Observation, networking implementation, all project targets |
| `CourierData` | `CourierDomain`, Foundation, system logging | SwiftUI, UIKit, `CourierUI`, `AppComposition` |
| `CourierUI` | `CourierDomain`, `AppNavigation`, `DesignSystem`, SwiftUI, UIKit, Foundation, Observation | `CourierData`, `AppComposition` |
| `AppComposition` | concrete project modules and UIKit | application target |
| `RouteReady` app | `AppComposition`, UIKit | feature and infrastructure implementation targets |

If a type needs a forbidden import, move the responsibility instead of adding the dependency.

## Code rules

1. A `FlowDefinition` exists only when the flow follows every rule of the contract, and nothing else can create one.
2. Typed numbers, bases, and multipliers use `Decimal`; the estimate becomes a whole number after one round-down operation.
3. Public domain values explicitly conform to `Sendable` where possible.
4. `FlowProgress` is a synchronous value type with no UI or data-loading dependency.
5. `OnboardingCoordinator` alone owns the mutable progress and navigation.
6. View models receive input values and completion closures. They never receive the router, coordinator, a flow, its progress, or a repository.
7. The texts of a question come from the flow; text of the app itself belongs in views or UI mappings, and domain errors remain typed.
8. DTOs, versions, JSON keys, and wire names remain private to `CourierData`.
9. Loading returns one whole flow, the whole built-in flow, or the request to update the app; never a mix.
10. No source names a step ID or an option ID of a particular flow; a screen is chosen by the type of a step.
11. An answer is stored by its step ID and never cleared; the path decides which answers are shown and used.
12. Do not add third-party package dependencies without updating the recorded decision and architecture in the same change.

## Deliberately absent abstractions

Do not introduce a generic HTTP stack, persistence layer, service locator, shared test-support package, analytics event bus, generic reducer framework, or production forecasting engine before its trigger in `docs/PLAN.md` occurs.

## New-type checklist

- Correct owner according to `docs/TYPE-GRAPH.md`.
- Struct or enum unless identity and lifetime require a class.
- `final` for reference types that are not designed for inheritance.
- `Equatable` or `Hashable` when the value is compared or stored in sets.
- Explicit `Sendable` for public domain/data values where valid.
- No already-existing type owns the responsibility.
