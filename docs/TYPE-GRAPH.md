# Type graph and ownership

This map identifies the target that owns each important type. If a new type needs an import its target forbids, move the responsibility instead of weakening the boundary.

## Source layout

| Target | Internal folders |
|---|---|
| `CourierDomain` | `Flow` for the flow, its rules, and the progress through it; `UseCases` for application operations and ports |
| `CourierData` | `Loading` for the bytes of a flow, `Mapping` for its format, `Repository` for the built-in flow and the fallback |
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
| Information | `InfoCard`, `HighlightCard`, `FeatureRow`, `SummaryRow` with its `LabelValueLayout`, `IconTile`, `IconCircle`, `NoteText`, and `ErrorText`, which also reads its message aloud |

## `AppNavigation`

| Type | Responsibility |
|---|---|
| `Coordinator` | Lifecycle boundary for coordinators: `start()` and the matching `stop()` |
| `NavigationRouter` | Platform navigation seam used by features: `setStack`, with `setRoot` for a single screen, `push`, and `pop(to:)` |
| `UIKitNavigationRouter` | `UINavigationController` adapter |
| `NavigationBackObserver` | Reports the stack index revealed by system Back navigation |

## `CourierDomain`

| Group | Types and responsibility |
|---|---|
| Flow | `FlowDefinition` is a flow that follows every rule, made from `StepDraft`; `FlowStep`, `StepContent`, `ChoiceCondition`, and `Estimate` are its parts, `OnboardingStepID` and `OptionID` its names, and `StepIcon` and `StepPicture` the artwork it can name |
| What the app could not use | `SkippedStep` and `FlowError` |
| Answers | `StepAnswer` and `FlowAnswers` keep answers by step ID; `FlowProgress` owns them and the position on the path: `rewind(to:)` keeps answers, `restart()` discards them, and `init(_:continuing:)` takes them into a newer flow |
| Typed numbers | `DecimalInputParser` and `DecimalInputError` check a typed number against the limits of its step |
| Sending port | `PlanSending` takes a `PlanSubmission`, which names a plan so that a retry repeats it, and answers with a `PlanResult` |
| Loading port | `FlowProviding`, `LoadedFlow`, and `LoadOnboardingUseCase` give a flow or the request to update, without transport details |

## `CourierData`

| Type | Responsibility |
|---|---|
| `FlowLoading` | Abstract source of the bytes of a flow |
| `BundledFlowLoader` | Reads the flow that ships with the app |
| `EnvironmentFlowLoader` | Serves a flow from the launch environment when present, for end-to-end automation in debug builds, and owns the variable name |
| `FlowReader`, `FlowDocumentDTO`, `FlowStepDTO`, and `FlowField` | Read the format and check the shape of every step |
| `FlowRepository` | Chooses between the flow, the built-in one, and the request to update, and logs what was skipped |
| `BuiltInFlow` | The bundled flow, read once, as the fallback |
| `StepType` | The names of the types of steps, for the flow and for the answers |
| `PlanDocumentDTO` | The document of a plan, exactly as `server-driven-app-contracts` describes it |
| `DevicePlanSender` | Stands in for the server: builds the document, sends it nowhere, and accepts the plan |
| `EnvironmentPlanSender` | Answers the first plans as the launch environment says, for end-to-end automation in debug builds, and owns the variable name |

## `CourierUI`

| Group | Types and responsibility |
|---|---|
| View models | `ChoiceViewModel`, for one option or several, and `InputViewModel` own screen state and completion callbacks |
| Views | `InfoView`, `ChoiceView`, `InputView`, and `SummaryView`, one for each kind of step, take their texts from the flow; `CompletionView`, `UpdateRequiredView`, and `OnboardingLoadingView` are not steps |
| Presentation | `StepStatus` tells the screen of a step what became of the plan, and `StatusMessage` shows it; `FlowReview` states the answers and the estimate in the words of the flow; extensions of `ScreenPicture` and `Icon` turn the names in a flow into artwork |
| Shared layout | `OnboardingScaffold` is the layout of every screen; `ScreenPicture` states what a step shows, and `ScreenPlan` decides from the window and the content where everything goes |
| Automation identity | `AccessibilityID` declares the structural identifiers the screens expose and `RouteReadyUITests` addresses, so neither side guesses a string |
| Assembly | `OnboardingScreenBuilding` is what the coordinator needs, with `StepActions` for the way back from a screen; `OnboardingStepFactory` builds the real screens by the type of a step |
| Coordination | `OnboardingCoordinator` owns the progress, screen identities, feature navigation, the sending of the plan, and the completion and update screens; `OnboardingNavigationRequest` is how a screen asks for backward movement without touching the router |

## `AppComposition`

| Type | Responsibility |
|---|---|
| `AppComposition` | Creates concrete loaders, the plan sender, use cases, factories, and coordinators |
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
