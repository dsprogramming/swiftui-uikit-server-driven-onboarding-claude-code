# Flow v2: review and proposal

> **Draft, 2026-12-25.** The decisions are recorded as D24 and D25 in [PLAN.md](PLAN.md); of the plan below, steps 1 to 3 are implemented, so the app shows version 2 and the answers are next.
> What the sections call "today" is version 1, the app as it was at the review.
> The review was made on commit `b788b3e`, the 0.0.3 release candidate, and nothing in it blocks that release.
The contract of the answers and the plan for all platforms were added on the same day, after the release.
The exact contracts now live in the `server-driven-app-contracts` repository; where this document differs from it, the specification is right.

The question behind the review: would a technical lead take this code as the start of a real product?

**Yes, on one condition: three things change first.**

| | Change | Why it comes first |
|---|---|---|
| **1** | **[The JSON contract](#1-the-json-contract)** | Today the server can only reorder the six steps the app was built with: every question, text, and option is in the app, and an unknown step disappears silently |
| **2** | **[Routing](#2-routing)** | The position in the flow was also the index in the navigation stack, so the first conditional step would have broken Back; done |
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
| A known step whose options are all unknown | The same, although [TESTING.md](TESTING.md#2-behavior-coverage) B5 says it is dropped with a warning | Accepted, because the options are content from the server |
| A new question or a changed text | Impossible | It appears without a new app |

Four causes stand behind the table:

- `StepDTO` is one flat shape for every step, so one unexpected field fails the decoding of the whole file.
- `OnboardingFlowValidator` requires `steps.count == StepKindID.allCases.count`, so a new kind in the app also makes every older flow invalid.
- A step type is a question of this product, such as `transport_mode`, so its texts, options, and icons are in Swift.
- The parameters of a step live in `config.json`, away from the step, so two steps of one kind could not differ.

The count rule is not needed for safety: `requires` and `produces` already reject a summary without its answers.

### Proposed contract

The server gives the questions, the texts, the options, and the names of the pictures.
The app knows five kinds of steps and how each of them looks:

| Type | Screen | Replaces |
|---|---|---|
| `info` | Tells something | `WelcomeView` |
| `single_choice` | One of several options | `TransportModeView`, `ServiceAreaView` |
| `multi_choice` | Several options, at least `minimumSelected` | `EquipmentReadinessView` |
| `input` | A typed value; `format` decides the keyboard and the check, and only `decimal` exists now | `WeeklyHoursView` |
| `summary` | The answers, the estimate, and Send plan | `CapacitySummaryView` |

The three in the middle are the only screens that ask something, and they do not know what they ask about.

```json
{
  "version": 2,
  "revision": "2027-01-10.3",
  "language": "en",
  "steps": [
    {
      "id": "transport",
      "type": "single_choice",
      "required": true,
      "title": "Choose your transport",
      "picture": "parcel",
      "params": {
        "label": "Transport",
        "options": [
          { "id": "bicycle", "title": "Bicycle", "icon": "bicycle" },
          { "id": "car", "title": "Car", "icon": "car" }
        ]
      }
    },
    {
      "id": "parking",
      "type": "single_choice",
      "required": false,
      "title": "Where do you park?",
      "when": [{ "step": "transport", "isOneOf": ["car"] }],
      "params": {
        "label": "Parking",
        "options": [{ "id": "street", "title": "On the street" }, { "id": "garage", "title": "In a garage" }]
      }
    }
  ]
}
```

The example is shortened; `docs/FLOW.md` in `server-driven-app-contracts` has every field and rule.

| Topic | Rule |
|---|---|
| Unknown step, or an input of an unknown format | `required` decides: `true` asks for an update, `false` skips the step and reports it |
| Condition | `when` is a list: every line has to be true ("and"), and a line names one or several options of an earlier choice ("or"); nothing is nested |
| Equipment by transport | Three `multi_choice` steps, one for each transport, each with its own `when`; no special rule is needed |
| Estimate | A base and factors: an input counts as itself, and a choice of one has a multiplier for every option |
| Pictures | `picture` is a name such as `clock`, and it means a whole theme: the app picks the version for a phone or a wide window and decides where it goes |
| Unknown picture | The step works without it, even a required one; the app logs the name, and the check before publishing rejects it |
| Look | Layout, colours, fonts, and sizes stay in the app |

What three equipment steps do to the rest:

- **Answers:** nothing has to be cleared any more.
  After a change from bicycle to car and back, the confirmed bicycle equipment is still there.
- **Path:** exactly one of the three steps is on it, so Back works as usual, and only its answer is sent.
- **Estimate:** nothing changes, because equipment was never a part of it.
- **Summary:** it shows only steps on the path, so there is one Equipment row.
- **The price:** shared options are repeated in the JSON, and a new transport without an equipment step is not noticed by the check.

Languages:

- One document has one language, and the app asks for it in the request.
- When any text lacks a translation, the server sends the whole flow in its default language.
- IDs are never translated, and all languages share one `revision`.
- For now everything is in English.

### What it costs

- **The compiler helps less.** Transport and area were enums, and now they are data, so the validator and the examples of the specification take over their checks.
- **A mistake on the server reaches the screen.** The app checks the shape and the references, not whether a text or a limit makes sense: 500 hours a week is a valid number.
- **Messages are more general,** such as "Choose a number from 5 to 60", because the app does not know that the number is hours.
- **The summary counts instead of naming:** "4 of 4" replaces "4 items ready", because the app does not know that they are items.
- **A new kind of screen** or a new format, such as a camera or a date, still needs a new version of the app.

Two rules belong to the exchange rather than to the document:

- The app sends the contract version, the step types, and the formats it supports, and the server never answers with a required step the app cannot show.
- There is one document under one `revision`: the content of `config.json` moves into the steps that use it.

An app that knows only version 1 rejects version 2 and falls back to its built-in flow, so the server has to choose the document by the version the app reports.

## 2. Routing

Done as step 2 of the [plan](#7-plan) and recorded as decision D24 in [PLAN.md](PLAN.md).

### What was wrong

Three places held the position: the UIKit stack, `OnboardingCoordinator.screenStack`, and `OnboardingFlow.cursor`.
They agreed only while the index of a screen equaled the index of a step.

A test skipped the service area by a condition and then went Back from the summary to weekly hours.
Continue opened weekly hours again instead of the summary, because the cursor had been set from the index of the screen.
A step made of several screens, such as a camera with a permission and a preview, would break the same assumption.

### What changed

The path is computed from the answers in one function, and a position in the navigation stack is a position on it.
In version 2 that is [`FlowProgress`](../LocalPackages/CourierOnboarding/Sources/CourierDomain/Flow/FlowProgress.swift) over `FlowDefinition.path(for:)`.

More rules followed from it and came with the new contract:

- Answers are kept by step ID, not by kind: today `OnboardingSession` has one field for each kind, so two steps of one kind would overwrite each other.
- A step names the step it depends on: in `when`, and the summary in the factors of its estimate.
- An answer to a step that the path no longer contains is not sent and not used in the estimate.
- No answer is cleared, so the hand-written line for transport and equipment in `OnboardingSession.apply` goes away.
- A missing answer shows an error with a way out; today a release build would show an empty screen, because `OnboardingStepFactory` returns `EmptyView` after an `assertionFailure`.

### Alternatives

| Option | When it fits |
|---|---|
| **A path in the current engine** | **Now; recommended** |
| Every step is a module with its own parameters, screen, and answer | More than about ten kinds of step, or several teams |
| The server returns the next step after every answer | Document checks and rules that differ by country, with a reliable connection |
| `NavigationStack(path:)` instead of UIKit | A new project; here it is not worth a rewrite, because the path fixes the actual defect |
| The server describes whole screens, down to layout and colours | Not recommended: every app would need an interpreter for them, and a camera or a map is still written in the app |

## 3. The answers

### When to send them

**Send everything once, from the last screen.**
Saving the answers on the device after every step is a separate improvement, and it comes later.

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
  "flow": { "version": 2, "revision": "2027-01-10.3", "language": "en" },
  "client": { "platform": "ios", "appVersion": "0.1.0" },
  "answers": [
    { "step": "transport", "type": "single_choice",
      "value": { "option": "bicycle" } },
    { "step": "equipment-bicycle", "type": "multi_choice",
      "value": { "options": ["insulated_delivery_bag", "phone_mount", "protective_helmet", "reflective_gear"] } },
    { "step": "area", "type": "single_choice",
      "value": { "option": "city_center" } },
    { "step": "availability", "type": "input",
      "value": { "decimal": "20" } }
  ],
  "skipped": [
    { "step": "pickup", "reason": "unsupported" }
  ],
  "shown": { "estimate": 48 }
}
```

| Field | Rule |
|---|---|
| `version` | The shape of this document; it changes separately from the version of the flow |
| `submissionId` | Made by the app at the first press of Send and kept for every retry, so a repeated request cannot create a second plan; a changed answer makes a new one |
| `flow` | The flow the person really saw, and its language; the built-in flow has a revision of its own, so the server can tell it apart |
| `answers` | Only the steps on the path, in the order of the path; a screen that asks nothing, such as Welcome, is not listed |
| `type` | Repeats the type from the flow, so an answer can be read without the flow |
| `value` | An object whose shape belongs to the step type, like `params` in the flow |
| `decimal` | A number with a point, written as text, so no client turns it into a binary fraction |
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
- `CourierData` builds the JSON, because the format stays there.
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
| Localization | Copy is English text in Swift; with version 2 most of it comes from the server in one language, and the rest stays deferred as TD3 |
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
| `check-invariants.sh`, INV-10 | It matched source text, so a correct refactoring failed; done, it now looks only for IDs of the built-in flow | Medium |
| `FlowWarning` | It was produced and never read; done, every skipped step is logged | Medium |
| `DecimalInputParser` | Accepts ASCII digits only, so Arabic digits are rejected | Low |
| `SelectionCard` | One of several and any of several sound the same to VoiceOver | Low |
| `OnboardingScreenBuilder` | Five positional arguments that ended with two closures were hard to read; done, `StepActions` names them | Low |
| `PrimaryButton`, `SecondaryButton` | Two copies of one button; already in TD8 | Low |

### Scope of the review

Read in full: the domain, data, UI, navigation, composition, and design-system sources, and the base classes of the end-to-end suite.
Read in part: the package tests and the end-to-end scenarios.
Not reviewed: the artwork, the scripts beyond the invariants, and the Android and web apps.

## 7. Plan

iOS is finished first, and macOS follows it.
Android and the web stay on version 1, with the flow built into them, until iOS and macOS are done.
macOS comes before the backend: like iOS, it starts with the adapter that works on the device, so it does not need a server.

| # | Step | Done when |
|---|---|---|
| **0** | **Decide** who owns the contract, what an unknown required step does, and when the answers are sent: [decided](#8-open-questions) | The answers are recorded as decisions in [PLAN.md](PLAN.md), together with step 2 |
| **1** | **Specification,** written as a draft in `server-driven-app-contracts`: general kinds of steps, texts from the server, the answers, the rules in words, and examples | Every valid example passes, and every broken one fails for its own reason |
| **2** | **iOS, routing:** the flow remembers the path instead of a position; done | A step skipped by a condition works with Back; the app looks the same as before |
| **3** | **iOS, flow version 2,** in two pull requests: first the reader with general steps and answers by step ID, then the screens made of them, with the update screen; done | Every flow in the specification gives the expected result; the built-in flow looks as before, except for the texts named [above](#what-it-costs) |
| **4** | **iOS, answers:** Send plan, the port, the adapter on the device, and the failure states; done | Every plan in the specification gives exactly its JSON; [D26](PLAN.md#d26--sending-a-plan) records the rest |
| **5** | **iOS, release:** the whole suite, and a check by hand on iPhone, iPhone Duo, and iPad (TD7) | The release is published, the specification gets its first tag, and the local rule against agent commits is back (TD9) |
| **6** | **macOS** on the shared C++ core: flow version 2, the answers, and Send plan with the adapter on the device | The core passes the same examples |
| **7** | **Backend:** gives the flow, takes the answers, checks them against the same examples | A plan sent from iOS and from macOS is stored once, even after a retry |
| **8** | **Android and web:** steps 2 to 4, and then Appium with fixtures of version 2 | They pass the same examples, and Appium passes in every language on iOS and Android |

Steps 2 and 4 are one pull request each, step 3 is two, and the app works after every one of them.

Three things to keep in mind:

- **Appium stays on release 0.0.3 of both apps** until step 8, because the platforms share its scenarios and fixtures; the new behavior of iOS is proved by its own UI tests.
- **iOS reads only version 2 after step 3.** No server sends version 1, so nothing needs both.
- **The examples are the proof.** One folder of flows, answers, and the expected JSON is read by every client and by the server, so nobody has to compare them by eye.

After step 7, in this order: loading the flow from the server with Try again, saved progress, pictures from the server (`pictureUrl`), city and street, the map point, and the camera.

What steps 2 to 4 change in the rules of this repository:

- **Decisions:** D5 to D9, D16, and D21; typed enums for transport, area, and equipment (D7) give way to IDs that come from the server.
- **Product constraints in `AGENTS.md`:** Welcome no longer has to be first, and equipment follows transport because the flow says so, not because the app does; a changed transport opens another equipment step instead of clearing the old one.
- **Behaviors:** B2 to B5, B7 to B10, B13, and B16.
- **Invariants:** INV-7 and INV-10 name the old types; the new ones keep the format inside `CourierData` and forbid IDs of a particular flow in the code of the app.
- **Identifiers for tests:** a screen is found by the ID of its step instead of a name such as `transportMode`.
- **[CONFIGURATION.md](CONFIGURATION.md) and the fixtures.**

Step 7 also changes the product constraint in `AGENTS.md` that there is no live networking.

## 8. Open questions

**Decided on 2026-12-25:**

- The contract belongs to a repository of its own, `server-driven-app-contracts`, because iOS, Android, web, the desktop, and the backend all read it.
- An unknown required step stops the flow with a request to update; the web is offered once the web app supports the step.
- The answers are sent once, at the end, as [section 3](#when-to-send-them) explains.
- The server gives the questions and the texts, and the app knows only general kinds of steps: three screens that ask, besides the first and the last.
- Everything is in English for now, and a document never carries several languages.
- Progress is not saved for now.
- The whole flow is one JSON; a request for every step would make each screen wait and is worth it only when the server has to decide the next step.
- Equipment is one step for each transport, so no answer is ever cleared.
- `input` has a `format`, and only `decimal` for now.
- Pictures are names and never stop a step; `pictureUrl` can come later.
- A condition has a simple "and" and a simple "or".
- The estimate is a base and factors.

**Later, before the step that needs it:**

- How long is saved progress kept, and is it personal data under the privacy policy?
- Which consent is needed before a street address or a photo is sent?
- Where do cities and streets come from, and may their names be stored?
