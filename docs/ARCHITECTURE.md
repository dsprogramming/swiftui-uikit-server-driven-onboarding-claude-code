# Architecture

## Package boundaries

RouteReady separates reusable application infrastructure from the courier onboarding feature.

### AppToolkit

`AppNavigation` defines the coordinator and navigation-router boundaries, plus the UIKit adapter.

### DesignSystem

`DesignSystem` is the only owner of the app's appearance: colour, typography, spacing, and size tokens, the icons and illustrations, and the components built from them.
It imports SwiftUI alone, knows nothing about couriers, and is described in the [design section](design/README.md).

### CourierOnboarding

- `CourierDomain` contains the flow and its rules, the answers and the progress through it, the estimate, the parser of typed numbers, and the loading port.
- `CourierData` reads the JSON of a flow, checks its shape, and falls back to the built-in flow.
- `CourierUI` contains Observation view models, SwiftUI screens, the step factory, and the onboarding coordinator.

Each target is organized by responsibility without introducing additional module boundaries:

- `CourierDomain/Flow` and `UseCases` separate the flow with its rules from application operations and ports.
- `CourierData/Loading`, `Mapping`, and `Repository` separate bytes, the format, and the choice between a flow, the built-in one, and an update.
- `CourierUI/Views`, `ViewModels`, `Presentation`, and `Formatting` separate rendering, mutable screen state, display metadata, and value formatting. Feature coordination remains visible at the target root.
- Tests mirror the production boundary with `Domain`, `Data`, and `UI` folders.
- `RouteReadyUITests` sits in the Xcode project rather than a package, because XCUITest cannot live in SwiftPM. It separates scenarios, step vocabulary, pages, and base behavior, and links `CourierUI` only to share `AccessibilityID`.

Production files normally declare one primary type. Small private helpers and nested identifiers stay beside the type whose implementation they support.

### AppComposition

`AppComposition` creates concrete loaders, use cases, the screen factory, and the root coordinator. The iOS application target imports this module and UIKit only.

In debug builds it wraps the bundled loader in `EnvironmentFlowLoader`, which lets end-to-end tests supply a flow through the launch environment. Release builds compile that path out, as decision D17 records.

## Dependency direction

```text
CourierUI ─────▶ CourierDomain ◀───── CourierData
     │
     ├─────────▶ AppNavigation
     └─────────▶ DesignSystem

AppComposition ─▶ all concrete modules
```

The domain does not depend on SwiftUI, UIKit, JSON, or application lifecycle code. Data cannot construct screens, and UI cannot decode a flow.

## Loading a flow

1. The coordinator immediately installs a loading screen.
2. `FlowReader` in `CourierData` checks the shape of the document, field by field, and turns every step into a `StepDraft`: a step, or the reason the app cannot show it.
3. `FlowDefinition` in `CourierDomain` checks the rules between the steps, leaves out optional steps that cannot be shown, and stops at the first required one.
   There is no other way to create it, so a flow that exists follows the contract.
4. `FlowRepository` answers with one of two results: a flow, or the request to update the app when a required step cannot be shown.
   Any other failure gives the built-in flow, and every skipped step and failure is written to the log.

The built-in flow is the JSON file that ships in the app, a copy of `contract/built-in-flow.json` in `server-driven-app-contracts`.
There is no second copy of it in Swift, so the texts cannot drift apart; a package test reads it, because a broken one would stop the app.

The tests read a copy of the examples of `server-driven-app-contracts`, made by `Scripts/update-specification.sh`, which also records the commit it came from.

## From a step to a screen

`OnboardingStepFactory` chooses the screen by the type of the step and never by its ID.

| Type of the step | Screen |
|---|---|
| `info` | `InfoView` |
| `singleChoice`, `multiChoice` | `ChoiceView` with `ChoiceViewModel`, which knows whether one option or several can be selected |
| `input` | `InputView` with `InputViewModel` |
| `summary` | `SummaryView`, and `CompletionView` after it |

The screens take every text from the flow; the app adds only what no flow is needed for, such as Continue and the message about a wrong number.
A flow names pictures and icons, and `ScreenPicture` and `Icon` turn the names into artwork of the design system.

## Navigation and stale work

`OnboardingCoordinator` owns the `FlowProgress`: the flow, the answers, and the position. Each asynchronous load and built screen receives a local identity. Only the active identity may replace the loading state or advance the flow. This protects against late cancellation, repeated actions, and callbacks from screens that are no longer visible.

UIKit owns the navigation stack while SwiftUI owns screen content. When an interactive Back gesture reveals an earlier controller, the navigation adapter reports its stack index and the progress is rewound to match it.

A stack index is a position on the path and not an index in the list of steps, because a step whose condition is not met is never on the path. What comes next is decided in one function, `FlowDefinition.path(for:)`, from the answers given so far.

Screens never push or pop themselves. A screen that offers backward movement calls back with an `OnboardingNavigationRequest`, and the coordinator turns it into `pop(to:)` on the router: to the first step, or to the choice a question depends on, however many screens are above it. Such a move lands on the same stack-index report as a system Back, so a requested move and a gesture rewind the progress the same way. A request from a screen the user has already left is rejected exactly like a stale completion.

## Sending the plan and completion

Send plan makes a `PlanSubmission`, the answers on the path with an ID, and gives it to `PlanSending`.
The summary stays until there is an answer, and the coordinator turns the answer into navigation, as [D26](PLAN.md#d26--sending-a-plan) records.
The task that sends belongs to the summary: Back, Start over, and `stop()` cancel it, and a cancelled task never touches the screen.

A `StepStatus` belongs to every step screen, and only the coordinator sets it: sending, not sent, rejected, or a changed flow.
It is the one thing a screen learns after it was built, so it is observable while everything else is a value.

After an answer that the flow is out of date, `FlowProgress(_:continuing:)` keeps the answers the new flow still accepts and finds the first question without one.
The router then gets every screen up to it at once through `setStack`, so Back works as if the courier had walked there.

When the plan is accepted, the coordinator installs a completion screen as the new root rather than pushing it, and only then reports the finished progress to its owner through `onFinish`.
The step stack is emptied at the same time, so the root index the router reports for the new screen cannot rewind the flow, and the replaced summary is as inert as any other screen the user has left.
Its button calls `FlowProgress.restart()`, which returns to the first step and discards every answer, and installs that step as the root.
The completion screen is not a step: a flow gives its texts, and can neither move nor remove it.

## Answers and the estimate

`FlowProgress` holds the answers by step ID, so two steps of one type never overwrite each other.
No answer is ever cleared: the path decides which of them are shown and used in the estimate.
After a change from a bicycle to a car and back, the equipment confirmed for the bicycle is still there.

The flow describes the estimate as a base and factors, and the app multiplies without knowing what it counts.
The product uses `Decimal` until it is rounded down once to a whole number.

## Engineering constitution

These invariants are the stable boundary for future changes. `Scripts/check-invariants.sh` checks the mechanical subset, while code review covers the judgement calls.

1. Dependencies follow the declared target graph; cycles and upward imports are forbidden.
2. `CourierDomain` remains platform-independent and contains no UIKit, SwiftUI, Observation, or transport implementation.
3. `CourierUI` never imports `CourierData`; configuration reaches it through domain values and injected dependencies.
4. The application target contains lifecycle code only and imports no feature implementation directly.
5. View models own screen state and intent methods, but never own navigation, a flow, its progress, or a repository.
6. Progress through a flow remains synchronous and independent of UIKit and asynchronous loading.
7. The format of a flow is read inside `CourierData`; domain and UI work with typed values.
8. Quantities use `Decimal`; a choice in the estimate needs a multiplier for every option.
9. Public domain values declare `Sendable` explicitly wherever their members permit it.
10. The app knows types of steps and never names a step or an option of a particular flow, so a new question needs no new app.
11. Local packages have no third-party dependencies unless the decision is recorded and the architecture documents are updated in the same change.
12. Screens in `CourierUI` take every colour, font, size, icon, and illustration from `DesignSystem`.
