# Screens

Every screen of RouteReady, what stands on it, and which picture it shows.
Component names lead to [DESIGN-SYSTEM.md](DESIGN-SYSTEM.md#6-how-each-component-is-built), and the rules that place them are in [ADAPTIVE-LAYOUT.md](ADAPTIVE-LAYOUT.md).
This is the built-in flow, whose texts are the same on every platform; another flow puts its own texts and options on the same components.
The sheets of sections 3 to 6 were taken before version 2 of the flow, so a few texts in them differ from the app.

## 1. What every screen has

From top to bottom: Back, a title, a description, the content, and one or two buttons, with one picture where there is room.

| Step | Back | Title space | Description to content | Picture in one column | Scene in a wide window |
|---|---|---|---|---|---|
| Welcome | No | 24 | 16 | `welcome`, edge to edge under the status bar | `movingParcel` |
| Transport | Yes | 24 | 24 | The scene, behind the title | `car` for a car, the parcel with the icon of a bicycle or a scooter, or the parcel alone before a choice |
| Equipment | Yes | 24 | 24 | The scene, behind the title | The parcel with the icon of every confirmed item, five at most |
| Service area | Yes | 24 | 24 | `service-area`, 24 above the button | `town` |
| Weekly hours | Yes | 24 | 24 | `availability`, in the middle of the free space; none while the field is focused | `clock` |
| Plan | Yes | 18 | 16 | None, because the capacity card has the parcel | The parcel alone |
| Ready | No | 14 under the picture, 24 without it | 16 | `ready`, above the title | `ready` |

Title space is the distance from the Back control, or from the picture above, to the title.

## 2. The phone, light and dark

The screenshots come from an iPhone 17 Pro, whose screen is 402 × 874 points.

### Welcome

| Light | Dark |
|:---:|:---:|
| <img src="images/screen-welcome-light.png" width="260" alt="Welcome in light: the parcel on the road above the title and three statements"> | <img src="images/screen-welcome-dark.png" width="260" alt="Welcome in dark"> |

- Content: one `InfoCard` with three `FeatureRow`s and the icons `sliders`, `privacy`, and `map`.
- Button: `PrimaryButton` "Build my plan".

### Transport

| Light | Dark |
|:---:|:---:|
| <img src="images/screen-transport-light.png" width="260" alt="Transport in light: the car behind the title, three options, Car selected"> | <img src="images/screen-transport-dark.png" width="260" alt="Transport in dark"> |

- Content: a `SelectionCard` per option, with the icons `bicycle`, `scooter`, and `car`.
- One option can be selected, and the scene behind the title follows the choice.
- Button: `PrimaryButton` "Continue", disabled until something is selected.

### Equipment

| Bicycle, light | Bicycle, dark | Car, light | Car, dark |
|:---:|:---:|:---:|:---:|
| <img src="images/screen-equipment-light.png" width="200" alt="Equipment for a bicycle in light: four items, two confirmed, Continue disabled"> | <img src="images/screen-equipment-dark.png" width="200" alt="Equipment for a bicycle in dark"> | <img src="images/screen-equipment-car-light.png" width="200" alt="Equipment for a car in light: three items confirmed and the parcel behind the title"> | <img src="images/screen-equipment-car-dark.png" width="200" alt="Equipment for a car in dark"> |

- Content: a `SelectionCard` per item, with the icons `bag`, `phone`, `helmet`, `vest`, and `document`.
- Every item is confirmed on its own, and a second tap takes the confirmation back.
- Buttons: `PrimaryButton` "Continue", disabled until every item is confirmed, and `SecondaryButton` "Change transport".
- The parcel stands behind the title while the whole list fits, which here holds for three items and for four.
  On a phone of 390 × 844 points the four items of a bicycle scroll, so the scene is gone.

### Service area

| Light | Dark |
|:---:|:---:|
| <img src="images/screen-service-area-light.png" width="260" alt="Service area in light: three options and the town above the button"> | <img src="images/screen-service-area-dark.png" width="260" alt="Service area in dark"> |

- Content: a `SelectionCard` per option, with the icons `city`, `house`, and `mix`.
- Button: `PrimaryButton` "Continue", disabled until something is selected.

### Weekly hours

| Empty, light | Empty, dark | Error, light | Error, dark |
|:---:|:---:|:---:|:---:|
| <img src="images/screen-weekly-hours-light.png" width="200" alt="Weekly hours in light: an empty field and the clock"> | <img src="images/screen-weekly-hours-dark.png" width="200" alt="Weekly hours in dark"> | <img src="images/screen-weekly-hours-error-light.png" width="200" alt="Weekly hours with a value below the minimum and a message under the field"> | <img src="images/screen-weekly-hours-error-dark.png" width="200" alt="The same error in dark"> |

- Content: a `FormField` with the icon `clock` and a decimal keyboard.
- Button: `PrimaryButton` "Continue", always enabled, because it is what shows the error.
- While the field is focused the clock leaves, and the content scrolls so that the message under the field stays above the keyboard.

### Plan

| Light | Dark |
|:---:|:---:|
| <img src="images/screen-summary-light.png" width="260" alt="The plan in light: 48 stops, four rows, and two buttons"> | <img src="images/screen-summary-dark.png" width="260" alt="The plan in dark"> |

- Content, 12 apart: `HighlightCard` with the `parcel` illustration, `InfoCard` with four `SummaryRow`s, and `NoteText`.
- A row shows the icon of the chosen option, or the icon of its step when several options or a number were given.
- Buttons: `PrimaryButton` "Send plan" and `SecondaryButton` "Start over".
- While the plan is sent the first button is disabled, shows a spinner, and says "Sending…"; after a failure it says "Try again".
- An `ErrorText` stands above the card when the plan was not sent or the questions have changed.
  The same text stands above the content of a step whose answer was rejected.

### Ready

| Light | Dark |
|:---:|:---:|
| <img src="images/screen-complete-light.png" width="260" alt="Ready in light: the parcel with a check mark, 48 stops, and three tiles"> | <img src="images/screen-complete-dark.png" width="260" alt="Ready in dark"> |

- Content, 12 apart: `InfoCard` and `NoteText`.
- The card holds a centred caption in `cardCaption`, the estimate in `bigNumber` and `textPrimary`, and three `IconTile`s 8 below it, with a side padding of 4 and 16 above and below.
- At accessibility text sizes the tiles stand one under another, 12 apart.
- Button: `PrimaryButton` "Plan another week".

### Loading

A spinner in `accent` and one line in `description` and `textSecondary`, 12 apart, in the middle of the `background`.
It has no picture and no bar.

## 3. A short window

Two buttons share a line, Welcome shows a lower scene, and nothing stands behind a title.

<img src="images/sheet-short-window.jpg" width="900" alt="Eight screens on an iPhone SE">

## 4. A wide window that is wider than tall

The scene and the title take the leading half, and the content with its buttons stands in the middle of the trailing half.

<img src="images/sheet-tablet-landscape.jpg" width="900" alt="All steps on an iPad in landscape, and one in dark">

An open iPhone Duo uses the same arrangement with smaller titles.

<img src="../images/duo-open.png" width="600" alt="Equipment on an open iPhone Duo">

## 5. A wide window that is taller than wide

The scene goes across the top, and a centred column follows it.

<img src="images/sheet-tablet-portrait.jpg" width="900" alt="All steps on an iPad in portrait, and one in dark">

## 6. Accessibility text sizes

Pictures and the icon circles of cards and rows give their room to the words, and the content scrolls under the buttons.

<img src="images/sheet-large-text.jpg" width="900" alt="Four screens at an accessibility text size">
