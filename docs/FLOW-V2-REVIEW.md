# Flow v2: review and proposal

> **Draft, 2026-12-25.** This is a proposal, not a decision: nothing here is implemented, and [PLAN.md](PLAN.md) stays the record of what was decided.
> The review was made on commit `b788b3e`, the 0.0.3 release candidate, and nothing in it blocks that release.
The contract of the answers and the plan for all platforms were added on the same day, after the release.
The exact contracts now live in the `routeready-spec` repository; where this document differs from it, the specification is right.

The question behind the review: would a technical lead take this code as the start of a real product?

**Yes, on one condition: three things change first.**

| | Change | Why it comes first |
|---|---|---|
| **1** | **[The JSON contract](#1-the-json-contract)** | Today the server can reorder steps but cannot add, remove, or repeat one, and an old app silently skips a step it does not know |
| **2** | **[Routing](#2-routing)** | The position in the flow is also the index in the navigation stack, so the first conditional step breaks Back |
| **3** | **[The answers](#3-the-answers)** | Nothing leaves the app at the end, and there is no agreed shape for what a server would receive |

Everything else is either in good shape or can wait for its turn in the [plan](#7-plan).

## 1. The JSON contract

### What it allows today

The flow must contain exactly one step of each of six kinds.
Welcome is first, the summary is last, and equipment follows transport, which leaves twelve valid orders of the four middle steps.
Beyond the order, the server controls the subset of options, the limits of weekly hours, the equipment lists, and the coefficients.

### What goes wrong

Each row was checked by feeding the JSON to `OnboardingDefinitionRepository`.

| The server sends | What happens | What should happen |
|---|---|---|
| An unknown step that the business requires | The step disappears, and nothing reads the warning | The app asks for an update |
| An unknown step whose `options` are objects | The whole configuration is replaced by the built-in one | Only that step is unknown |
| An unknown step without an `id` | The same | The step is reported as malformed, and the rest is judged without it |
| A flow without weekly hours or without an area | The same | Accepted when nothing later needs the answer |
| Two steps of one kind | The same | Accepted, because their IDs differ |
| A known step whose options are all unknown | The same, although [TESTING.md](TESTING.md#2-behavior-coverage) B5 says it is dropped with a warning | One documented rule |
| 500 hours a week | Accepted | Rejected, because a week has 168 |

Three causes stand behind the table:

- `StepDTO` is one flat shape for every step, so one unexpected field fails the decoding of the whole file.
- `OnboardingFlowValidator` requires `steps.count == StepKindID.allCases.count`, so a new kind in the app also makes every older flow invalid.
- The parameters of a step live in `config.json`, away from the step, so two steps of one kind could not differ.

The count rule is not needed for safety: `requires` and `produces` already reject a summary without its answers.

### Proposed contract

```json
{
  "version": 2,
  "revision": "2027-01-10.3",
  "steps": [
    { "id": "welcome", "type": "welcome", "required": true },
    { "id": "city", "type": "city_search", "required": true,
      "params": { "countryId": "UA" } },
    { "id": "street", "type": "street_search", "required": true,
      "params": { "cityFrom": "city" } },
    { "id": "transport", "type": "transport_mode", "required": true,
      "params": { "options": ["bicycle", "scooter", "car"] } },
    { "id": "pickup", "type": "map_point", "required": false,
      "params": { "lat": 50.45, "lon": 30.52, "radiusMeters": 3000 },
      "when": { "step": "transport", "is": "car" } }
  ]
}
```

The example shows the shape and is not a complete courier flow.

| Field | Rule |
|---|---|
| `version` | The shape of the document; it changes only when an old app could misread it |
| `revision` | The content; it is stored with the answers, so support knows which flow a person saw |
| `required` | An unknown or malformed step with `true` stops the flow and asks for an update; with `false` it is skipped and reported |
| `params` | Belongs to the step type and is decoded by that type, so one odd step cannot fail the others |
| `when` | A condition on an earlier answer; the validator rejects a condition on a later step |
| `cityFrom` | Names the step whose answer this one needs, and changing that answer clears this one |

Two rules belong to the exchange rather than to the document:

- The app sends the contract version and the step types it supports, and the server never answers with a required step the app cannot show.
- There is one document under one `revision`: the content of `config.json` moves into the `params` of the steps that use it.

An app that knows only version 1 rejects version 2 and falls back to its built-in flow, so the server has to choose the document by the version the app reports.

## 2. Routing

### What is wrong today

Three places hold the position: the UIKit stack, `OnboardingCoordinator.screenStack`, and `OnboardingFlow.cursor`.
They agree only while the index of a screen equals the index of a step.

A test skipped the service area by a condition and then went Back from the summary to weekly hours.
Continue opened weekly hours again instead of the summary, because the cursor had been set from the index of the screen.
A step made of several screens, such as a camera with a permission and a preview, breaks the same assumption.

### Proposed change

The flow remembers the path the courier took, and the next step is computed from the answers.

```swift
public struct OnboardingFlow: Sendable {
    public let steps: [OnboardingStep]
    /// The steps on the navigation stack, in the order the courier reached them.
    public private(set) var path = [0]
    public private(set) var session = OnboardingSession()

    public var depth: Int { path.count - 1 }

    public mutating func advance(with output: StepOutput) -> OnboardingStep? {
        session.apply(output)
        let current = path[path.count - 1]
        guard let next = steps.indices.first(where: { $0 > current && isNeeded(steps[$0]) }) else { return nil }
        path.append(next)
        return steps[next]
    }

    public mutating func rewind(to depth: Int) {
        path.removeSubrange((min(max(0, depth), path.count - 1) + 1)...)
    }
}
```

The coordinator changes one line: `index < flow.cursor` becomes `index < flow.depth`.
In a prototype this touched two files and about thirty lines, the skipped step then worked with Back, and after `cursor` was renamed to `depth` the package tests passed, except the one that pins the rule of exactly six steps, which the prototype had removed.

Three more rules follow from it:

- Answers are kept by step ID, not by kind: today `OnboardingSession` has one field for each kind, so two steps of one kind would overwrite each other.
- A step names the step it depends on, as `cityFrom` does; equipment gets `transportFrom`, and the summary names the steps it calculates from.
- An answer to a step that the path no longer contains is not sent and not used in the estimate.
- Clearing dependent answers follows from `requires` instead of a hand-written line for each pair in `OnboardingSession.apply`.
- A missing answer shows an error with a way out; today a release build would show an empty screen, because `OnboardingStepFactory` returns `EmptyView` after an `assertionFailure`.

### Alternatives

| Option | When it fits |
|---|---|
| **A path in the current engine** | **Now; recommended** |
| Every step is a module with its own parameters, screen, and answer | More than about ten kinds of step, or several teams |
| The server returns the next step after every answer | Document checks and rules that differ by country, with a reliable connection |
| `NavigationStack(path:)` instead of UIKit | A new project; here it is not worth a rewrite, because the path fixes the actual defect |
| The server describes whole screens | Not recommended: a camera or a map is still written in the app |

## 3. The answers

### When to send them

**Send everything once, from the last screen, and save every answer on the device as soon as it is given.**

| | Once, at the end | After every step |
|---|---|---|
| Changing an earlier answer | Costs nothing: the server never saw the old one | The server has to undo it, and everything that depended on it |
| Bad connection | Matters once, on one screen with Try again | Can stop the person on any step |
| Validity | The server judges a complete plan | The server stores half-finished plans and has to clean them up |
| Personal data | Leaves the device after the person presses Send | Leaves it even when the person gives up |
| Continue on another device | No | Yes |
| The server chooses the next step | No, the conditions are in the flow | Yes |

The last two rows are the only reasons to send every step, and the product has neither today.
If one appears, the same document is sent earlier and incomplete, as a draft, so the choice made now does not have to be undone.

Three things are not answers and do not wait for the last screen:

- **A search**, such as cities and streets, is a request of its own.
- **A photo** is uploaded on its step, and the answer is the ID of the upload.
- **Where people leave** is analytics: an event has the ID of the step and never the answer.

### Proposed contract

It mirrors the flow: the same step IDs, the same types, and the same option IDs, so one can be read next to the other.

```json
{
  "version": 1,
  "submissionId": "8f6c1c0e-5a0b-4a53-9b1e-0d3a3c0f7b11",
  "flow": { "version": 2, "revision": "2027-01-10.3" },
  "client": { "platform": "ios", "appVersion": "0.1.0" },
  "answers": [
    { "step": "transport", "type": "transport_mode",
      "value": { "option": "bicycle" } },
    { "step": "equipment", "type": "equipment_readiness",
      "value": { "items": ["insulated_delivery_bag", "phone_mount", "protective_helmet", "reflective_gear"] } },
    { "step": "area", "type": "service_area",
      "value": { "option": "city_center" } },
    { "step": "availability", "type": "weekly_hours",
      "value": { "hours": "20" } }
  ],
  "skipped": [
    { "step": "pickup", "reason": "unsupported" }
  ],
  "shown": { "weeklyStops": 48 }
}
```

| Field | Rule |
|---|---|
| `version` | The shape of this document; it changes separately from the version of the flow |
| `submissionId` | Made by the app at the first press of Send and kept for every retry, so a repeated request cannot create a second plan; a changed answer makes a new one |
| `flow` | The flow the person really saw; the built-in flow has a revision of its own, so the server can tell it apart |
| `answers` | Only the steps on the path, in the order of the path; a screen that asks nothing, such as Welcome, is not listed |
| `type` | Repeats the type from the flow, so an answer can be read without the flow |
| `value` | An object whose shape belongs to the step type, like `params` in the flow |
| `hours` | A decimal with a point, written as text, so no client turns it into a binary fraction |
| `skipped` | Optional steps this app does not know; a step left out by its condition is not listed, because the server can work that out |
| `shown` | What the person saw; the server calculates the estimate itself and only compares |

The server walks the same flow with the same answers and accepts the plan only when it reaches the same end.
That makes `params`, `when`, and `value` one contract: a new step type is not finished until all three are described.

### What the person sees

The button on the summary becomes **Send plan**, and Start over stays.

| What happens | What the app does |
|---|---|
| It is being sent | The button shows progress, and a second press does nothing |
| Accepted | The completion screen replaces the stack, as D16 says |
| No connection, a timeout, or a server error | The summary stays with every answer, a message, and Try again with the same `submissionId` |
| An answer is rejected | The server names the step ID and a code, and the app opens that step with the message |
| The flow is out of date | The app loads the new flow, keeps the answers that still fit, and opens the first step without one |

This replaces the idea in the platform roadmap that a plan is sent in the background and a failure stays hidden: after pressing Send, a person has to know whether it was sent.

### Before there is a server

- `CourierDomain` gets a port that takes a finished plan and answers accepted, rejected, or failed.
- `CourierData` builds the JSON, because wire IDs stay there; today they are only read, so the mapping back has to be added.
- The first adapter works on the device: it builds and checks the document, sends nothing, and answers accepted.
- A debug build can be told to answer rejected or failed, so every row of the table above is tested before a server exists.
- Until a real server receives the plan, the completion screen says that this is a demo and that nothing left the device.

With HTTP, only the adapter changes.

## 4. The test case: country, city, street

The country arrives in the JSON, cities are searched while the person types, and the street search depends on the chosen city.
A prototype with a simulated server worked on an iPhone simulator, from the welcome screen to the street search.

| Result | Detail |
|---|---|
| Size | 5 new files, 12 changed files, about 240 lines |
| Untouched | `OnboardingCoordinator` and `AppNavigation` |
| Where the request lives | A port in `CourierDomain`, an adapter in `CourierData`, and a view model that owns the task |
| Stale answers | A slow answer to an old query did not replace the newer one |
| Dependent answers | Another city cleared the street, and the same city kept it |
| Had to change | The rule of exactly six steps, and INV-10, which matches the text of a source line |

What the prototype did not have and a product needs:

- a network client with timeouts, typed errors, and Try again;
- a compact result row, because a selection card leaves room for one result above the keyboard;
- a lazy list for long results, because `ScrollingContent` is a plain stack;
- identifiers for results that do not depend on their position, because the list changes with every answer.

**Map point.** It should fit well: the radius check is a domain rule, and MapKit stays in `CourierUI`.

**Camera.** It is harder: a permission, a retake, and an upload that outlives the screen.
Its answer should be the ID of the uploaded photo, and it should wait until progress is saved.

These two were judged from the code and were not prototyped.

## 5. Gaps before a product

They are deliberate in a reference app and become necessary in a product.

| Gap | Today |
|---|---|
| Result | `RootCoordinator` only logs that setup finished; the answers go nowhere, and [section 3](#3-the-answers) proposes what to do |
| Progress | Nothing is saved, so closing the app starts again |
| Failure | Any configuration error silently becomes the built-in flow, without Try again and without telling the person |
| Localization | Copy is English text in Swift; deferred as TD3 |
| Analytics | No events, so nobody sees where people leave; deferred as TD4 |

## 6. Code style and quality

### Strong

- Module boundaries are enforced by the compiler and by `Scripts/check-invariants.sh`.
- Domain values cannot be created invalid: `WeeklyHours`, `EquipmentReadiness`, and `CapacityConfiguration` all check themselves.
- The targets build in Swift 6 mode, with no `try!`, no `as!`, no `@unchecked Sendable`, and no silenced lint rule.
- Files are small, the longest has 188 lines, and comments explain why rather than what.
- The design system is a package of its own, and screens hold no raw colour, font, or distance.
- Layout is a pure function, `ScreenPlan`, so it is tested without a simulator.
- Tests describe behavior, and [TESTING.md](TESTING.md#2-behavior-coverage) maps every behavior to its proof.

### To improve

| Where | What | Weight |
|---|---|---|
| `FormField` | An error appears under the field, but VoiceOver is not told about it | Medium |
| `check-invariants.sh`, INV-10 | It matches source text, so a correct refactoring fails; the package tests already prove most of these rules | Medium |
| `FlowWarning` | It is produced and never read, not even logged | Medium |
| `WeeklyHoursParser` | Accepts ASCII digits only, so Arabic digits are rejected | Low |
| `SelectionCard` | One of several and any of several sound the same to VoiceOver | Low |
| `OnboardingScreenBuilder` | Five positional arguments that end with two closures are hard to read at the call site; a small struct of actions would name them | Low |
| `PrimaryButton`, `SecondaryButton` | Two copies of one button; already in TD8 | Low |

### Scope of the review

Read in full: the domain, data, UI, navigation, composition, and design-system sources, and the base classes of the end-to-end suite.
Read in part: the package tests and the end-to-end scenarios.
Not reviewed: the artwork, the scripts beyond the invariants, and the Android and web apps.

## 7. Plan

The contracts and the routing come before the macOS app and before the backend.
The shared C++ core of the desktop apps would otherwise be written twice, and the backend would serve and store a format that is about to change.
macOS comes before the backend: like the other apps, it starts with the adapter that works on the device, so it does not need a server.

| # | Step | Done when |
|---|---|---|
| **0** | **Decide** who owns the contract, what an unknown required step does, and when the answers are sent: [decided](#8-open-questions) | The answers are recorded as decisions in [PLAN.md](PLAN.md), together with step 2 |
| **1** | **Specification,** written as a draft in `routeready-spec`: JSON Schema of the flow and of the answers, the rules in words, and examples | Every valid example passes, and every broken one fails for its own reason |
| **2** | **iOS, routing:** the path, answers by step ID, and clearing of dependent answers | A step skipped by a condition works with Back; the app looks the same as before |
| **3** | **iOS, flow version 2:** `params`, `required`, `when`, `revision`, and the update screen | Every row of [what goes wrong](#what-goes-wrong) behaves as its last column says |
| **4** | **iOS, answers:** Send plan, the port, the adapter on the device, and the failure states | The same answers give exactly the JSON of the example in the specification |
| **5** | **Android and web:** steps 2 to 4 | They read the same examples and produce the same JSON as iOS |
| **6** | **Appium:** fixtures of version 2, and scenarios for a conditional step, a required unknown step, and a failed send | All languages pass on iOS and Android |
| **7** | **macOS** on the shared C++ core: flow version 2, the answers, and Send plan with the adapter on the device | The core passes the same examples |
| **8** | **Backend:** gives the flow, takes the answers, checks them against the same examples | A plan sent from each app, macOS included, is stored once, even after a retry |

Each of the steps 2 to 4 is a pull request of its own, and the app works after every one of them.

Three things to keep in mind:

- **Appium tests released apps**, and both platforms share the fixtures, so the suite moves to version 2 only when both apps have released it.
- **Version 1 can go.** No server sends it, so the apps read only version 2 after step 3, and the bundled files move with them.
- **The examples are the proof.** One folder of flows, answers, and the expected JSON is read by every client and by the server, so nobody has to compare them by eye.

After step 8, in this order: loading the flow from the server with Try again, saved progress, city and street, the map point, and the camera.

Steps 2 to 4 change decisions D5 to D7 and D16, behaviors B2 to B5, B8, and B13, INV-10, [CONFIGURATION.md](CONFIGURATION.md), and the fixtures.
Step 8 also changes the product constraint in `AGENTS.md` that there is no live networking.

## 8. Open questions

**Decided on 2026-12-25:**

- The contract belongs to a repository of its own, `routeready-spec`, because iOS, Android, web, the desktop, and the backend all read it.
- An unknown required step stops the flow with a request to update; the web is offered once the web app supports the step.
- The answers are sent once, at the end, as [section 3](#when-to-send-them) explains.

**Later, before the step that needs it:**

- How long is saved progress kept, and is it personal data under the privacy policy?
- Which consent is needed before a street address or a photo is sent?
- Where do cities and streets come from, and may their names be stored?
