# The flow

The app is driven by one JSON document, the flow: the questions, the texts, the options, the order, the conditions, and the estimate.
Its contract is version 2, fixed at tag `v1.0.0` of the `server-driven-app-contracts` repository, because every platform and the backend read it; `docs/FLOW.md` there has every field and rule.
This page says what is particular to this app.

## Where a flow comes from

| Source | When |
|---|---|
| [`flow.json`](../LocalPackages/CourierOnboarding/Sources/CourierData/Resources/flow.json) in the app | Always for now; there is no server yet |
| The launch environment, under `ROUTEREADY_RESOURCE_FLOW` | Only in a debug build, for end-to-end tests |

The file is a copy of `contract/built-in-flow.json` in the specification.
Do not edit it here: change the specification and run `Scripts/update-specification.sh`.

## What a change of the flow can do without a new app

- Add, remove, or reorder questions, and change every text.
- Ask a question only after certain answers.
- Change the options, how many of them have to be selected, and the limits of a number.
- Change or remove the estimate.

A new type of step, a new `format` of an input, or a new picture needs a new version of the app.

## What the app does with a flow it cannot use

| The flow has | What the courier sees |
|---|---|
| A required step the app cannot show | A request to update the app, with Try again |
| An optional step the app cannot show | The flow without it; the log names the step |
| Another version, broken JSON, two steps with one ID, or no summary at the end | The built-in flow |
| A picture or an icon the app does not have | The step without the picture, or with a general icon; the log names it |

A flow is used as a whole or not at all, so questions of one flow never meet the estimate of another.

## How a picture is shown

`picture` names a theme, and the app picks the version for the window:

| Name | One column | Wide window |
|---|---|---|
| `welcome` | Illustration under the status bar | The parcel on its way |
| `parcel` | Scene behind the title | The parcel with the icons of the selected options, or the car when only a car is selected |
| `town` | Illustration above the buttons | The town |
| `clock` | Illustration in the free space | The clock |
| `ready` | Illustration above the title | The finished delivery |
| None | Nothing | The parcel alone |

The summary shows no picture in one column, because its card has one.

## A flow for end-to-end tests

The text from the launch environment replaces the bytes of the file and nothing else, so it goes through the same reader and the same rules.
The fixtures live in `RouteReadyUITests/Fixtures` and are listed in [TESTING.md](TESTING.md#flow-fixtures).
Release builds do not compile the override, so a launch setting can never change what a courier sees.

## The answers

Send plan on the summary builds one document with every answer; `docs/ANSWERS.md` in the specification has its fields and rules.
There is no server yet, so the app builds the document, sends it nowhere, and accepts it, and the completion screen says so.

A debug build answers the first plans as the launch environment says, under `ROUTEREADY_PLAN_RESULTS`, and accepts the rest.
The value is a list separated by commas:

| Result | What the app does |
|---|---|
| `failed` | Shows that the plan was not sent, with Try again |
| `rejected:<step>` | Opens the step with a message |
| `flow_out_of_date` | Loads the flow again and keeps the answers that fit |
| `waiting` | Goes on sending, as on a connection that hangs |

## A flow from a server

A server needs two adapters, injected in `AppComposition`: a `FlowLoading` that asks for the flow, and a `PlanSending` that sends the answers.
The built-in flow stays as the fallback, and nothing else in the app changes.
