# Architecture

## Package boundaries

RouteReady separates reusable application infrastructure from the courier onboarding feature.

### AppToolkit

- `DesignSystem` contains small SwiftUI primitives used across screens.
- `AppNavigation` defines the coordinator and navigation-router boundaries, plus the UIKit adapter.

### CourierOnboarding

- `CourierDomain` contains value objects, flow validation, session state, ports, parsing, and capacity calculation.
- `CourierData` decodes versioned resources, maps wire values into domain values, validates the complete definition, and provides an atomic fallback.
- `CourierUI` contains Observation view models, SwiftUI screens, the step factory, and the onboarding coordinator.

### AppComposition

`AppComposition` creates concrete loaders, use cases, the screen factory, and the root coordinator. The iOS application target imports this module and UIKit only.

## Dependency direction

```text
CourierUI ─────▶ CourierDomain ◀───── CourierData
     │
     ├─────────▶ AppNavigation
     └─────────▶ DesignSystem

AppComposition ─▶ all concrete modules
```

The domain does not depend on SwiftUI, UIKit, configuration files, or application lifecycle code. Data cannot construct screens, and UI cannot decode transport payloads.

## Configuration loading

1. The coordinator immediately installs a loading screen.
2. Flow and product configuration resources load concurrently.
3. DTOs decode only inside `CourierData`.
4. Mappers translate wire identifiers into domain enums and value objects.
5. `OnboardingFlowValidator` checks completeness, uniqueness, lifecycle positions, and step prerequisites.
6. The flow and coefficients cross into the app together as one `OnboardingDefinition`.
7. Any loading, decoding, mapping, or validation failure replaces the entire definition with built-in values.

Atomic replacement prevents a valid flow from being paired with invalid or unrelated coefficients.

## Navigation and stale work

`OnboardingCoordinator` owns the current flow, session answers, and navigation progress. Each asynchronous load and built screen receives a local identity. Only the active identity may replace the loading state or advance the flow. This protects against late cancellation, repeated actions, and callbacks from screens that are no longer visible.

UIKit owns the navigation stack while SwiftUI owns screen content. When an interactive Back gesture reveals an earlier controller, the navigation adapter reports its stack index and the domain cursor rewinds to match it.

## Domain model

The session contains only:

- `TransportMode`
- `EquipmentReadiness`
- `ServiceArea`
- `WeeklyHours`

`EquipmentReadiness` can only be created when every configured item for the selected transport is confirmed. Selecting a different transport clears any existing readiness value. `WeeklyHours` can only be created within configured bounds. `CapacityConfiguration` requires a positive base throughput and a positive multiplier for every selectable transport and area. `CapacityInput` can only be created from a complete planning session.

The flow contract makes the dependency explicit:

```text
TransportMode ──▶ EquipmentReadiness

TransportMode ───────┐
EquipmentReadiness ──┤
ServiceArea ─────────┼──▶ CapacitySummary
WeeklyHours ─────────┘
```

The final estimate uses `Decimal` until it is rounded down to a whole number of stops.
