# Architecture

## Package boundaries

RouteReady separates reusable application infrastructure from the courier onboarding feature.

### AppToolkit

`AppNavigation` defines the coordinator and navigation-router boundaries, plus the UIKit adapter.

### DesignSystem

`DesignSystem` is the only owner of the app's appearance: colour, typography, spacing, and size tokens, the icons and illustrations, and the components built from them.
It imports SwiftUI alone, knows nothing about couriers, and is described in the [design section](design/README.md).

### CourierOnboarding

- `CourierDomain` contains value objects, flow validation, session state, ports, parsing, and capacity calculation.
- `CourierData` decodes versioned resources, maps wire values into domain values, validates the complete definition, and provides an atomic fallback.
- `CourierUI` contains Observation view models, SwiftUI screens, the step factory, and the onboarding coordinator.

Each target is organized by responsibility without introducing additional module boundaries:

- `CourierDomain/Models`, `Flow`, and `UseCases` separate values, progression rules, and application operations.
- `CourierData/Loading`, `Mapping`, and `Repository` separate bytes, wire translation, and definition assembly.
- `CourierUI/Views`, `ViewModels`, `Presentation`, and `Formatting` separate rendering, mutable screen state, display metadata, and value formatting. Feature coordination remains visible at the target root.
- Tests mirror the production boundary with `Domain`, `Data`, and `UI` folders.
- `RouteReadyUITests` sits in the Xcode project rather than a package, because XCUITest cannot live in SwiftPM. It separates scenarios, step vocabulary, pages, and base behavior, and links `CourierUI` only to share `AccessibilityID`.

Production files normally declare one primary type. Small private helpers and nested identifiers stay beside the type whose implementation they support.

### AppComposition

`AppComposition` creates concrete loaders, use cases, the screen factory, and the root coordinator. The iOS application target imports this module and UIKit only.

In debug builds it wraps the bundled loader in `EnvironmentOverrideResourceLoader`, which lets end-to-end tests supply a configuration section through the launch environment. Release builds compile that path out, as decision D17 records.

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

## Flow version 2

The reader of version 2 stands next to the current one until the screens move to it.

1. `FlowReader` in `CourierData` checks the shape of the document, field by field, and turns every step into a `StepDraft`: a step, or the reason the app cannot show it.
2. `FlowDefinition` in `CourierDomain` checks the rules between the steps, leaves out optional steps that cannot be shown, and stops at the first required one.
   There is no other way to create it, so a flow that exists follows the contract.
3. `FlowProgress` holds the answers by step ID and a position on the path.
   The path is worked out from the answers in `FlowDefinition.path(for:)`, and no answer is ever cleared.

The tests read a copy of the examples of `routeready-spec`, made by `Scripts/update-specification.sh`, which also records the commit it came from.

## Navigation and stale work

`OnboardingCoordinator` owns the current flow, session answers, and navigation progress. Each asynchronous load and built screen receives a local identity. Only the active identity may replace the loading state or advance the flow. This protects against late cancellation, repeated actions, and callbacks from screens that are no longer visible.

UIKit owns the navigation stack while SwiftUI owns screen content. When an interactive Back gesture reveals an earlier controller, the navigation adapter reports its stack index and the flow rewinds its path to match it.

`OnboardingFlow` remembers the path: the steps the courier reached, in order. A step whose condition is not met is never on it, so a stack index is a position on the path and not an index in the list of steps. What comes next is decided in one private function of the flow, from the answers given so far.

Screens never push or pop themselves. A screen that offers backward movement calls back with an `OnboardingNavigationRequest`, and the coordinator turns it into `pop()` or `popToRoot()` on the router. Both land on the same stack-index report as a system Back, so a requested move and a gesture rewind the flow the same way. A request from a screen the user has already left is rejected exactly like a stale completion.

## Completion

When the summary finishes, the coordinator installs a completion screen as the new root rather than pushing it, and only then reports the finished session to its owner through `onFinish`.
The step stack is emptied at the same time, so the root index the router reports for the new screen cannot rewind the flow, and the replaced summary is as inert as any other screen the user has left.
Plan another week calls `OnboardingFlow.restart()`, which returns the path to Welcome and discards the session, and installs Welcome as the root.
The completion screen is not a configurable step: configuration cannot move or remove it, and the flow contract does not mention it.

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

## Engineering constitution

These invariants are the stable boundary for future changes. `Scripts/check-invariants.sh` checks the mechanical subset, while code review covers the judgement calls.

1. Dependencies follow the declared target graph; cycles and upward imports are forbidden.
2. `CourierDomain` remains platform-independent and contains no UIKit, SwiftUI, Observation, or transport implementation.
3. `CourierUI` never imports `CourierData`; configuration reaches it through domain values and injected dependencies.
4. The application target contains lifecycle code only and imports no feature implementation directly.
5. View models own screen state and intent methods, but never own navigation, the onboarding flow, the session, or a repository.
6. `OnboardingFlow` remains synchronous and independent of UIKit and asynchronous resource loading.
7. Wire identifiers and JSON vocabulary are translated inside `CourierData`; domain and UI work with typed values.
8. Validated domain quantities use value objects and `Decimal`; configuration maps must cover every selectable case.
9. Public domain values declare `Sendable` explicitly wherever their members permit it.
10. Product dependencies are client-validated: equipment requires transport, the summary requires every session value, and changing transport clears stale equipment readiness.
11. Local packages have no third-party dependencies unless the decision is recorded and the architecture documents are updated in the same change.
12. Screens in `CourierUI` take every colour, font, size, icon, and illustration from `DesignSystem`.
