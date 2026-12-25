# Type graph and ownership

This map identifies the target that owns each important type. If a new type needs an import its target forbids, move the responsibility instead of weakening the boundary.

## Source layout

| Target | Internal folders |
|---|---|
| `CourierDomain` | `Models` for domain values, `Flow` for the validated graph and runtime state, `UseCases` for application operations and ports |
| `CourierData` | `Loading` for resource bytes, `Mapping` for DTO translation, `Repository` for complete definition assembly and fallback |
| `CourierUI` | `Views`, `Scaffold` for the layout every step shares, `ViewModels`, `Presentation`, and `Formatting`; coordination and screen assembly stay at the target root |
| `CourierOnboardingTests` | `Domain`, `Data`, and `UI`, mirroring the boundary under test |

A file owns one primary type unless supporting declarations are private, nested, or inseparable from that type's implementation.

## `DesignSystem`

| Group | Types and responsibility |
|---|---|
| Tokens | `ColorToken`, `TextStyle`, `Spacing`, `Radius`, `Size`, `Motion`, and `NavigationBarMetrics` hold every style value once |
| Artwork | `Icon` and `Illustration` name the assets; `IllustrationView` draws one as decoration |
| Layout | `ScreenGeometry` measures the window, its insets, and the fold; `ScreenLayout` chooses the arrangement and its sizes |
| Scenes | `SceneView` assembles a picture of any size for a `SceneSubject` |
| Actions | `PrimaryButton` and `SecondaryButton`, drawn by `ActionButtonStyle` |
| Choice | `SelectionCard` with its `SelectionMark` |
| Input | `FormField`, a labelled input with the keyboard variant a caller requests; `NumberKeyboard` picks the docked one on an iPad |
| Information | `InfoCard`, `HighlightCard`, `FeatureRow`, `SummaryRow` with its `LabelValueLayout`, `IconTile`, `IconCircle`, and `NoteText` |

## `AppNavigation`

| Type | Responsibility |
|---|---|
| `Coordinator` | Lifecycle boundary for coordinators: `start()` and the matching `stop()` |
| `NavigationRouter` | Platform navigation seam used by features: `setRoot`, `push`, `pop`, and `popToRoot` |
| `UIKitNavigationRouter` | `UINavigationController` adapter |
| `NavigationBackObserver` | Reports the stack index revealed by system Back navigation |

## `CourierDomain`

| Group | Types and responsibility |
|---|---|
| Options | `TransportMode`, `ServiceArea`, and `EquipmentItem` are typed domain identities |
| Equipment | `EquipmentConfiguration` validates complete requirement maps; `EquipmentReadiness` proves all required items were confirmed for one transport |
| Availability | `WeeklyHoursBounds`, `WeeklyHours`, `WeeklyHoursParser`, and `WeeklyHoursError` validate user input |
| Capacity | `CapacityConfiguration`, `CapacityInput`, `DeliveryCapacity`, and `CalculateDeliveryCapacityUseCase` calculate a whole-stop estimate |
| Flow contract | `OnboardingStepID`, `OnboardingStep`, `StepCondition`, `SessionKey`, `StepOutput`, `FlowWarning`, `FlowValidationError`, `ValidatedFlow`, and `OnboardingFlowValidator` define and validate the graph |
| Runtime state | `OnboardingSession` and `OnboardingFlow` own the answers and the path of the steps the courier reached; `rewind(to:)` keeps answers, `restart()` discards them |
| Flow version 2 | `FlowDefinition` is a flow that follows every rule, made from `StepDraft`; `FlowStep`, `StepContent`, `ChoiceCondition`, and `Estimate` are its parts, `StepIcon` and `StepPicture` the artwork it can name, `SkippedStep` and `FlowError` what the app could not use |
| Answers of version 2 | `StepAnswer` and `FlowAnswers` keep answers by step ID; `FlowProgress` owns them and the position on the path |
| Loading port | `OnboardingDefinition`, `OnboardingDefinitionProviding`, and `LoadOnboardingUseCase` expose a complete definition without transport details |

## `CourierData`

| Type | Responsibility |
|---|---|
| `OnboardingResource` | Names the two local resource sections |
| `OnboardingResourceLoading` | Abstract byte-loading seam |
| `BundledOnboardingResourceLoader` | Reads processed package resources |
| `EnvironmentOverrideResourceLoader` | Serves a section from the launch environment when present, for end-to-end automation in debug builds, and owns the variable names |
| DTOs and mappers | Decode versioned JSON and translate wire IDs into domain values |
| `FlowReader`, `FlowDocumentDTO`, `FlowStepDTO`, and `FlowField` | Read version 2 of the flow and check its shape; the screens do not use them yet |
| `OnboardingDefinitionRepository` | Loads both resources concurrently, validates them, and applies atomic fallback |
| `BuiltInDefinition` | Compiled fallback that cannot fail because a resource is missing |

## `CourierUI`

| Group | Types and responsibility |
|---|---|
| View models | `ChoiceViewModel`, `EquipmentReadinessViewModel`, and `WeeklyHoursViewModel` own screen state and completion callbacks |
| Views | `WelcomeView`, `TransportModeView`, `EquipmentReadinessView`, `ServiceAreaView`, `WeeklyHoursView`, `CapacitySummaryView`, `SetupCompleteView`, and `OnboardingLoadingView` own presentation copy |
| Shared layout | `OnboardingScaffold` and `ChoiceView` are reusable and receive their copy from the owning screen view; `ScreenPicture` states what a step shows, and `ScreenPlan` decides from the window and the content where everything goes |
| Automation identity | `AccessibilityID` declares the structural identifiers the screens expose and `RouteReadyUITests` addresses, so neither side guesses a string |
| Assembly | `OnboardingDependencies` and `OnboardingStepFactory` connect domain steps, and the completion that follows them, to screens |
| Coordination | `OnboardingCoordinator` owns flow state, screen identities, feature navigation, and the completion screen; `OnboardingNavigationRequest` is how a screen asks for backward movement without touching the router |

## `AppComposition`

| Type | Responsibility |
|---|---|
| `AppComposition` | Creates concrete loaders, use cases, factories, and coordinators |
| `RootCoordinator` | Owns the application-level navigation lifecycle and applies the design system to the navigation bar |

## Application target

`AppDelegate` and `SceneDelegate` contain application lifecycle integration. Feature logic does not live in this target.

## Deliberately absent

The following abstractions do not exist until their revisit trigger in `docs/PLAN.md` fires:

- generic HTTP client, endpoint hierarchy, retry policy, or URL-session test layer;
- persistence repository or state-restoration service;
- DI container, service locator, or global application environment;
- analytics pipeline or feature-specific event bus;
- generic reducer/effect framework for the small screen state machines;
- shared test-support package used only by one feature;
- production route optimizer or forecasting engine.
