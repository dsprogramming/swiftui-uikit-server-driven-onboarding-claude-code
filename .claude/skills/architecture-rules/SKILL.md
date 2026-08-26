---
name: architecture-rules
description: Load before creating or moving a Swift type, changing imports, or altering a RouteReady package boundary.
---

# RouteReady architecture rules

Full rationale: `CLAUDE.md`, `docs/ARCHITECTURE.md`, and `docs/TYPE-GRAPH.md`.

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

1. Domain values validate themselves at construction and use typed enums instead of raw server strings.
2. Fractional hours, rates, and multipliers use `Decimal`; the capacity result becomes `Int` only after one round-down operation.
3. Public domain values explicitly conform to `Sendable` where possible.
4. `OnboardingFlow` is a synchronous value type with no UI or data-loading dependency.
5. `OnboardingCoordinator` alone owns the mutable flow and navigation progress.
6. View models receive input values and completion closures. They never receive the router, coordinator, flow, session, or repository.
7. User-facing text belongs in views or UI mappings; domain errors remain typed.
8. DTOs, versions, JSON keys, and wire-ID mapping remain private to `CourierData`.
9. Resource loading returns one complete definition or one complete fallback—never a mixed pair.
10. Equipment requirements cover every transport and contain non-empty unique items.
11. Changing transport invalidates equipment readiness, and the summary requires every session key.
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
