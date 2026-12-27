# Testing

This document says what RouteReady tests, where each test lives, and how to run it.
Its center is the [behavior table](#2-behavior-coverage): every product rule has an ID and the tests that prove it, so a gap is visible as an empty cell rather than discovered by a courier.

> **Why the UI tests use XCUITest.** Swift Testing has no UI automation API: it cannot launch the app, query its elements, or tap a control. XCUITest, the UI-testing part of XCTest, does that. `RouteReadyUITests` is therefore the repository's only XCTest target, while every package test uses Swift Testing.

Coverage percentage is not a target, as decision [D12](PLAN.md#d12--testing) records.
Behavior at architectural and product boundaries is.

## 1. Layers

| Layer | Framework | Where | How it runs | Size |
|---|---|---|---|---|
| Domain, data, UI logic, and design tokens | Swift Testing | `LocalPackages/*/Tests`, host | `Scripts/test.sh`, in milliseconds | 109 tests in 19 suites |
| UIKit navigation adapter | Swift Testing | `AppToolkit/Tests/AppNavigationTests`, behind `#if canImport(UIKit)` | `Scripts/test.sh --uikit`, on a simulator | 8 tests in 1 suite |
| End-to-end flow | XCUITest (XCTest) | `RouteReadyUITests` | `Scripts/uitest.sh`, on a simulator, a few minutes | 25 scenarios |
| Architecture and product invariants | Shell | `Scripts/check-invariants.sh` | `--self-test`, then the real tree | 12 invariants |
| Claude Code hooks | Shell and Python | `Scripts/test-hooks.sh`, `guard-bash.py --self-test` | First step of `Scripts/verify.sh` | 13 checks, 58 guard cases |

`Scripts/verify.sh` runs every layer except the end-to-end suite, which is a release gate because it costs minutes rather than seconds.
It is also required after any change to a screen, an accessibility identifier, the coordinator, or a configuration fixture.
The last step of `Scripts/verify.sh` sums the `Test run with N tests in M suites` lines from `Scripts/test.sh --uikit --app` and fails when the total differs from the counts in `README.md`.
The simulator run executes the three-test navigation-seam suite again, so the sum is 120 tests in 21 suites while the distinct set is 117 tests across 20 suites.

## 2. Behavior coverage

IDs are stable: a behavior that changes keeps its ID, and a retired one is not reused.
A port of the app to another platform implements the same behaviors and adds its own column to this table.

| ID | Behavior | Package tests | End-to-end scenarios |
|---|---|---|---|
| B1 | A loading screen shows at once, and the loaded flow then starts at its first step | Coordinator: *A completed load replaces the loading screen*; Flow repository: *The flow that ships with the app is complete*; Composition: *The real bundled graph loads* | Every scenario starts here |
| B2 | The flow decides the questions, the texts, and the order, and the app adds no rule about a particular one | Flow specification: every example, among them a new question, another product, and another order | `testAServerCanReorderTheSteps`, `testANewQuestionAppearsOnlyWhenItsWholeConditionHolds` |
| B3 | A flow has unique IDs, one summary at the end, and references only to earlier steps; an optional step the app cannot show is left out, and a required one asks for an update with Try again | Flow specification: every example; Flow repository: two tests; Coordinator: *A flow that needs a newer app shows the request to update* | `testARequiredStepTheAppDoesNotKnowAsksForAnUpdate` |
| B4 | A flow of another version, or one that cannot be loaded or read, is replaced by the built-in one | Flow repository: *A flow the app cannot read is replaced*, *A source that fails is replaced* | `testAnUnsupportedFlowIsReplacedByTheBuiltInOne` |
| B5 | An unknown picture or icon never stops a step: one column shows nothing, a wide window a general scene, and a row a general icon | Flow specification: three examples; Flow reader: *A picture and an icon the app does not have are absent*; Artwork a flow can name: two tests | — |
| B6 | A choice of one offers Continue only once something is selected | View models: *A choice of one needs a selection* | `testAChoiceStepWithholdsContinueUntilSomethingIsSelected`, `testServiceAreaWithholdsContinueUntilSomethingIsSelected` |
| B7 | A choice of several offers Continue once the number of options the flow asks for is selected, which can be none | View models: *A choice of several continues only with enough options*, *A choice of several that needs none may stay empty* | `testEquipmentWithholdsContinueUntilEveryItemIsConfirmed` |
| B8 | Every transport has equipment of its own, and what was confirmed for one is there again after changing to another and back; Change transport returns to the transport whatever is between | Coordinator: *Changing an earlier choice returns past the screens between*, *The equipment confirmed for a transport is there again* | `testEveryTransportKeepsTheEquipmentConfirmedForIt`, `testANewQuestionAppearsOnlyWhenItsWholeConditionHolds` |
| B9 | A typed number accepts a point or a comma, and must follow the limits and the precision of its step | Typed numbers: six tests; View models: *A wrong number stays on the screen* | `testHoursBelowTheMinimumKeepTheCourierOnTheStep`, `testHoursAboveTheMaximumAreRejectedAndFractionsAccepted`, `testTheLimitsOfTheHoursComeFromTheFlow` |
| B10 | The estimate multiplies the base and the factors of the flow in `Decimal`, and is rounded down once | Flow specification: every plan, among them one where binary fractions would lose a stop | Exact numbers in `testBuildsAPlanFromWelcomeToSummary` (48), `testHoursAboveTheMaximumAreRejectedAndFractionsAccepted` (30), `testTheLimitsOfTheHoursComeFromTheFlow` (20) |
| B11 | Back, whether the system's or a requested one, rewinds to the visible step and keeps every answer; Start over is such a move to the top | Coordinator: four tests of going back; View models: *An earlier answer is there again* | `testSystemBackKeepsAnEarlierAnswerAvailable`, `testStartingOverKeepsEarlierAnswersForReview`, `testGoingBackWhileThePlanIsSentReturnsToTheAnswers` |
| B12 | A repeated callback, or one from a screen the courier has left, cannot advance or navigate | Coordinator: four stale-work tests; Completion: *the summary it replaced can neither finish nor navigate* | — |
| B13 | An accepted plan replaces the whole stack with the completion screen, which states the estimate and offers no way back, and reports the plan to the owner once | Completion: *An accepted plan replaces the whole stack*, *The root index the router reports for the completion screen does not rewind* | `testSendingThePlanShowsTheCompletedPlan` |
| B14 | Planning another week starts at the first step with no answers, once per tap, and not at all after the coordinator stops | Progress through a flow: *Starting again discards every answer*; Completion: three tests | `testPlanningAnotherWeekStartsWithNoAnswers` |
| B15 | Every screen scrolls instead of compressing, and every option and the action stay within reach, at accessibility text sizes and with a long list from the flow | — | `testEveryStepStaysUsableAtAccessibilityTextSizes`, `testALongListFromTheFlowScrollsUnderAPinnedContinue` |
| B16 | The summary has a row for every answered step on the path, in the words of the flow, and the unit of the estimate is singular for exactly one | Review of the answers: four tests | — |
| B17 | The UIKit adapter replaces, pushes, and pops the real stack and reports the index on top | Navigation seam: three tests; UIKit adapter: eight tests on a simulator | Exercised by every scenario |
| B18 | Only a debug build lets the launch environment replace the flow, and the replacement goes through the same rules | Flow repository: *Automation can replace the flow through the environment*; Composition: *A debug build lets automation replace the flow* | Every fixture scenario |
| B19 | Every screen passes the system accessibility audit: contrast, Dynamic Type, clipped text, element descriptions, traits, and hit regions | — | `testEveryScreenPassesTheAccessibilityAudit`, `testTheRequestToUpdatePassesTheAccessibilityAudit` |
| B20 | Every colour, text style, icon, and illustration matches the design specification in both appearances, and every text pair keeps a 4.5:1 contrast | Colour tokens: four tests; Typography and sizes: four tests; Icons and illustrations: three tests | Contrast through B19 |
| B21 | The window decides the arrangement of a screen, whether its picture fits, and whether its buttons stay fixed, and a window that changes size keeps the step and the answers | Screen layout: twelve tests; Screen plan: nine tests | `testTurningTheDeviceKeepsTheStepAndItsAnswer`, on an iPad; on an upright iPhone it proves only that nothing is lost |
| B22 | A step whose condition is not met is skipped, Back returns to the screen before it, and a changed answer works out the path again | Flow specification: every plan; Progress through a flow: two path tests; Coordinator: *Back after a skipped step returns to the screen before it* | `testANewQuestionAppearsOnlyWhenItsWholeConditionHolds` |
| B23 | A flow is read as the specification says: every example gives its expected steps, skipped steps, or error, and every plan its path and estimate | Flow specification: five tests over every example; Flow reader: five tests; Progress through a flow: five tests | — |
| B24 | A plan becomes exactly the document of the specification: the answers on the path in their order, what was skipped, and the estimate shown | Flow specification: *Every plan becomes exactly the document*; Plan senders: *The device accepts a finished plan* | — |
| B25 | The summary stays while the plan is sent and offers no second press; Back and Start over cancel the sending, and a late answer changes nothing | Sending a plan: *The summary stays while the plan is sent*, *Going back while the plan is sent cancels it*, *A stopped coordinator ignores the answer* | `testGoingBackWhileThePlanIsSentReturnsToTheAnswers` |
| B26 | A plan that did not arrive leaves the summary with every answer, a message, and Try again; a retry repeats the ID of the plan, and a changed answer or the next week makes a new one | Sending a plan: *Try again repeats the same plan*, *A plan with a changed answer is a new one*, *The next week is a new plan* | `testAPlanThatWasNotSentCanBeSentAgain` |
| B27 | A rejected answer opens its step with a message, which goes away when the answer changes | Sending a plan: two tests of a rejection | `testARejectedAnswerOpensItsStep` |
| B28 | After an answer that the flow is out of date, the app loads the current one, keeps the answers that still fit, and opens the first question without one, or the summary | Sending a plan: two tests of a new flow; Progress through a flow: *A newer flow takes the answers that still fit* | `testAnOutdatedFlowIsLoadedAgainWithTheAnswersThatFit` |
| B29 | Only a debug build lets the launch environment decide the answers to a plan | Plan senders: *Automation answers the first plans*; Composition: *A debug build lets automation answer a plan* | Every scenario of B25 to B28 |

A dash means the behavior is fully decided below the user interface, so an end-to-end scenario would repeat a package test at a hundred times the cost.

## 3. Package tests

Package tests follow [`.claude/skills/swift-testing-style`](../.claude/skills/swift-testing-style/SKILL.md): descriptive behavior names, typed assertions instead of display strings, parameterized boundary tables, and fakes in the test target that uses them.

The coordinator suites share one harness in `CourierOnboardingTests/UI/CoordinatorTestSupport.swift`:

- `FakeRouter` records every navigation event and reports top indices the way `UINavigationController` does;
- `Gate` answers a load or a sent plan only when the test says so, which makes the order of asynchronous work observable;
- `ScreenRecorder` records every screen built, with the callbacks the coordinator handed it, so a test can call back from a screen that is no longer on top;
- `FinishRecorder` records every plan the coordinator reports as finished.

`SpecificationTests` reads the examples of `server-driven-app-contracts` from `CourierOnboardingTests/Specification`, one test case for each file.
They are a copy: do not edit them here, change the specification and run `Scripts/update-specification.sh`.

No test sleeps.
A test that waits does so on a continuation the fake resumes, so a pass means the behavior happened rather than that it happened quickly enough.

## 4. End-to-end tests

This is the one target that imports XCTest, because Swift Testing cannot drive a user interface.
The suite follows [`.claude/skills/ui-testing`](../.claude/skills/ui-testing/SKILL.md).
A scenario reads as what a courier does, steps implement that vocabulary against pages, and pages hold the element queries.

```text
RouteReadyUITests/
├── Tests/      25 scenarios, no element query
├── Steps/      the courier's vocabulary and the expectations a scenario states
├── Pages/      one type per screen
├── Base/       ScreenPage, OnboardingUITestCase, BuiltInFlow, ConfigurationFixture
└── Fixtures/   JSON flows
```

### Flow fixtures

A scenario that needs another flow launches with one of the files in `RouteReadyUITests/Fixtures`:

| Fixture | What it changes | Used by |
|---|---|---|
| `flow-area-first.json` | The service area comes before the transport | B2 |
| `flow-new-questions.json` | The area comes before the equipment, a new question about parking is asked only with a scooter or a car in the city center, and an optional step has an unknown type | B2, B8, B22 |
| `flow-unknown-step.json` | A required step has an unknown type | B3, B19 |
| `flow-unsupported-version.json` | Version 3 of the contract, with two steps | B4 |
| `flow-narrow-hours.json` | At most 10 hours, and the estimate is the hours times two | B9, B10 |
| `flow-long-list.json` | Eight items for a bicycle | B15 |

The scenario places the file's text in the launch environment under `ROUTEREADY_RESOURCE_FLOW`.
`AppComposition` installs `EnvironmentFlowLoader` in debug builds only, so a release build cannot be steered by a launch setting.
The text then travels through the same reader, rules, and fallback as the bundled file, so a fixture can only exercise the app's rules and never bypass them.
The design and its alternatives are recorded as decision [D17](PLAN.md#d17--configuration-override-for-automation).

The answers to a plan are chosen the same way, under `ROUTEREADY_PLAN_RESULTS`, through the `answerThePlans(with:)` step.

The fixtures are plain flows with no Swift in them, so another client of the same contract can reuse them unchanged.

### What a scenario asserts

- The estimate's number, with the arithmetic in a comment, rather than that some estimate appeared.
- An unavailable action, then the input that makes it available, so a broken control cannot pass as a correctly disabled one.
- A rejected value, then an accepted one on the same step, so a field that ignores input cannot pass as one that validates it.
- That every screen passes `try app.performAccessibilityAudit()`. The only issue ignored is contrast on a disabled control, which WCAG 1.4.3 exempts; it is dismissed in the issue handler with that reason, not by turning an audit type off.
- That text cut by the edge of the scrolling content passes too: the audit judges a picture of the screen and misreads half a row, so the scenario scrolls the text into view and audits it whole.
- That a screen is audited at rest: a button fades after a tap even with animations off, so the scenario waits until two pictures of it in a row are the same.
- That an audit which gave no verdict runs again, at most three times on one screen: the system stops an audit after 15 seconds, and a stalled app on a slow CI machine can take longer. An issue the audit did find is never retried this way.

### What keeps the suite fast

Three rules took the first eighteen scenarios from ten minutes to under three on the same simulator, without dropping a check:

- **One reading instead of many questions.** Every property of an `XCUIElement` is a separate request to the app, so `ScreenReading` takes the whole screen in one and answers every question about frames from it.
- **No lost second.** `waitForExistence` looks for the first time after a second, even when the element is already on the screen; `appears(within:)` looks at once and then twenty times a second.
- **No animations.** The suite launches the app with `ROUTEREADY_ANIMATIONS=off`, which `AppComposition` honors in debug builds only, so a scenario waits for the app and never for an animation.

### How long a scenario waits

A scenario waits up to 60 seconds for the first screen after a launch and up to 20 seconds for each step after it.
The limits are for a slow CI machine, where the app can stall for many seconds; a wait ends as soon as the element is there, so they cost a fast machine nothing.
A screen that never appears still fails the scenario, only later.

### Rows that are off the screen

A row stays in the element hierarchy while it is off the screen, so a query finds it whether or not a courier can see it.
`ScreenPage.reveal` scrolls until the whole row is visible, and the pages call it before they tap a row.
The content is a plain stack, so this works for every row; a lazy list would create a row only near the screen, and `reveal` would then have to scroll before it can find one.

The whole-flow scenario also checks the layout: on every step up to the summary, each action spans the width between equal margins.

## 5. Guards for the agent

`Scripts/test-hooks.sh` drives each Claude Code hook with the JSON payload Claude Code sends:

- the Bash guard refuses a chained commit and ignores other tools, after its own self-test proves 36 refusals and 22 allowed commands across all nine rules;
- the lint hook returns a violating Swift file to the agent, passes a clean one, ignores other files, and reports a missing SwiftLint instead of passing silently;
- the stop hook blocks on a violated invariant and names it, lets holding invariants through, and does not block a stop that is already continuing.
- the shared settings file still carries the sandbox switches, the empty network allow list, the three write exceptions, the CoreSimulator lookup, the three excluded wrappers, and the `rsync`, `*.pem`, and `*.key` deny entries.

A mutation run, replacing a hook's blocking exit with success, makes the script fail, which is the proof that it checks something.

## 6. Running

| Command | What runs | When |
|---|---|---|
| `Scripts/test.sh` | Every package on the host | While editing |
| `Scripts/test.sh CourierOnboarding` | One package | While editing that package |
| `Scripts/test.sh --uikit` | Packages, then the UIKit adapter on a simulator | After touching `AppNavigation` |
| `Scripts/test-hooks.sh` | Every hook and the Bash guard | After touching `.claude/hooks/` |
| `Scripts/verify.sh` | Hooks, invariants, lint, packages, the UIKit adapter, and the app build | Before calling any change done |
| `Scripts/uitest.sh` | The end-to-end suite on a simulator | Before a release, and after changing a screen, an identifier, the coordinator, or a fixture |

`UITEST_DEVICE`, or `--device` as the first argument, picks the simulator for the simulator commands by name or UDID, so parts of the suite can run side by side on two of them; [D15](PLAN.md#d15--end-to-end-automation) explains why the scripts resolve a name to a UDID.

### In continuous integration

[`.github/workflows/ci.yml`](../.github/workflows/ci.yml) runs `Scripts/verify.sh` and then `Scripts/uitest.sh` on a macOS runner for every push to `main`, every pull request, every version tag, and on demand from **Actions → CI → Run workflow**, where another macOS runner image can be chosen when the default one has no free machine.
The end-to-end job keeps its `.xcresult` bundle as an artifact, with screenshots of any failure, and retries a failed scenario once; the bundle shows each retry.
A scenario that hangs is stopped after ten minutes and retried too, as [DELIVERY.md](DELIVERY.md#permissions-concurrency-and-artifacts) describes.
The workflow uses the same scripts as a person, so a green run means the same thing in both places, as decision [D20](PLAN.md#d20--continuous-integration-and-releases) records.

## 7. Not automated

| What | Why | How it is checked instead |
|---|---|---|
| Truncated labels at large text sizes | An accessibility label reports the full string whether or not it is drawn | By eye, in the release-readiness check |
| Visual regressions | Snapshot testing would add the third-party dependency decision D13 excludes | By eye, in the release-readiness check |
| Coverage percentage | Not a target under D12 | The behavior table above |
