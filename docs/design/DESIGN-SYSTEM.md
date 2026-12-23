# Design system

The appearance of RouteReady lives in one package, `LocalPackages/DesignSystem`, and screens take it from there.
This document lists what the package holds and what a port of the app has to match; the reasons are in decision [D22](../PLAN.md#d22--the-design-system-is-its-own-package).

The source is design 5.0.
When this document and a picture disagree, the numbers here win.

## 1. Rules

1. A screen states no colour, font, size, distance, or image name of its own; `Scripts/check-invariants.sh` enforces this as INV-12.
2. A value that is missing is added to a token first and used second.
3. A token keeps the name it has in the design, so every platform speaks the same vocabulary.
4. There are no shadows and no gradients.

## 2. Colours

`ColorToken`, with values in `DesignSystem.xcassets`.

| Token | Light | Dark | Use |
|---|---|---|---|
| `background` | `#E9F5F3` | `#0D2422` | Screen background |
| `card` | `#FFFFFF` | `#17332F` | Cards, input, Back, secondary button |
| `selectionBorder` | `#0B6E69` | `#7FDCCB` | Border of a selected card, focused input |
| `textPrimary` | `#12302E` | `#EAF7F4` | Titles, card labels, values |
| `textSecondary` | `#456462` | `#A5C2BE` | Descriptions, notes, row labels |
| `placeholder` | `#5E7977` | `#8FAFAA` | Input placeholder |
| `iconBackground` | `#FFE3D8` | `#4A2B21` | Icon circle |
| `icon` | `#B23A14` | `#FFB59C` | Icon |
| `iconBackgroundSelected` | `#FF8A66` | `#FF8A66` | Icon circle, selected |
| `iconSelected` | `#3A1206` | `#3A1206` | Icon, selected |
| `radioBorder` | `#7B9694` | `#7F9F9A` | Empty check mark ring |
| `accent` | `#0B6E69` | `#7FDCCB` | Check mark fill, text cursor |
| `buttonPrimary` | `#0B6E69` | `#7FDCCB` | Primary button |
| `buttonPrimaryText` | `#FFFFFF` | `#0D2422` | Primary button text, check mark |
| `buttonDisabled` | `#CDDFDC` | `#1F3B37` | Disabled button |
| `buttonDisabledText` | `#5F7C79` | `#7F9F9A` | Disabled button text |
| `highlight` | `#0B6E69` | `#7FDCCB` | Capacity card |
| `highlightText` | `#FFFFFF` | `#0D2422` | Capacity number |
| `highlightSecondary` | `#D5F0EB` | `#1F4A44` | Capacity label |
| `divider` | `#E3EEEC` | `#26463F` | Row dividers |
| `sceneSky` | `#CFE9E4` | `#143431` | Sky of a scene, also behind the title |
| `sceneRoad` | `#12302E` | `#06110F` | Road of a scene |
| `sceneRoadMarking` | `#FFFFFF` | `#7FDCCB` | Dashes on the road |
| `sceneBubble` | `#FFFFFF` | `#256059` | Circle behind an icon in the sky |
| `launchBackground` | `#0B6E69` | `#0D2422` | Launch screen |

`launchBackground` belongs to the app target as `LaunchBackground`, because the system draws the launch screen before any package code runs.
`ColorToken.error` reuses `icon`: the design has no error colour, and this one passes the contrast check in both appearances.

## 3. Typography

`TextStyle`, set in SF Pro Rounded and scaled with Dynamic Type through `.textStyle(_:)`.

| Token | Size | Line height | Weight | Tracking |
|---|---|---|---|---|
| `screenTitle` | 34 | 40 | Heavy | -0.4 |
| `screenTitleSmall` | 30 | 36 | Heavy | -0.4 |
| `screenTitleMedium` | 36 | 42 | Heavy | -0.4 |
| `screenTitleLarge` | 44 | 52 | Heavy | -0.4 |
| `screenTitleExtraLarge` | 46 | 54 | Heavy | -0.4 |
| `description` | 18 | 25 | Regular | 0 |
| `descriptionLarge` | 20 | 28 | Regular | 0 |
| `cardLabel` | 20 | 26 | Bold | 0 |
| `button` | 19 | 24 | Bold | 0 |
| `bigNumber` | 38 | 48 | Heavy | -0.6 |
| `inputValue` | 28 | 34 | Heavy | 0 |
| `rowValue` | 17 | 22 | Bold | 0 |
| `rowLabel` | 17 | 22 | Regular | 0 |
| `cardCaption` | 15 | 20 | Regular | 0 |
| `note` | 14 | 19 | Regular | 0 |
| `smallLabel` | 14 | 19 | Bold | 0 |

## 4. Spacing and sizes

`Spacing`, `Radius`, and `Size`, in points on a 390 × 844 screen.
Larger and shorter windows are described in [ADAPTIVE-LAYOUT.md](ADAPTIVE-LAYOUT.md).

| Element | Value |
|---|---|
| Screen side padding | 24 |
| Back control to title | 24, or 18 on the summary |
| Title to description | 8 |
| Description to content | 24, or 16 on Welcome, the summary, and the completion screen |
| Selection card | At least 92 high, radius 28, border 2, 14 between cards |
| Card inner padding | 16 leading, 18 trailing |
| Icon circle | 60 with a 34 icon, 44 with 26, or 34 with 21 |
| Selection mark | 26 |
| Information card | Radius 28, side padding 16 |
| Highlighted card | At least 112 high |
| Feature row, summary row | At least 60 and 50 high |
| Button | At least 60 high, radius 30, 12 between buttons |
| Buttons to the bottom | 16 above the safe area, which is 50 above the edge of a phone with a home indicator |

## 5. Components

| Component | Used for | States |
|---|---|---|
| `PrimaryButton` | The one action that moves forward | Enabled, disabled, pressed |
| `SecondaryButton` | An action beside it | Enabled, disabled, pressed |
| `SelectionCard` | An option or an item to confirm | Selected, not selected, pressed |
| `FormField` | A labelled input | Empty, focused, filled, with an error |
| `InfoCard` | Groups rows or tiles | — |
| `HighlightCard` | The estimate on the summary | — |
| `FeatureRow`, `SummaryRow`, `IconTile` | Content of an `InfoCard` | — |
| `NoteText` | Small print under a card | — |
| `SceneView` | The picture of a wide or a short window, and the scene behind a title | — |

## 6. Artwork

- `Icon` names 17 icons drawn on a 24-point grid with a 1.7 stroke, tinted by the component that shows them.
- `Illustration` names five illustrations for a phone and six parts from which `SceneView` assembles a picture of any size, with separate light and dark artwork where they differ.
- An illustration is decoration: VoiceOver skips it, and `OnboardingScaffold` shows it only while the whole content fits beside it without scrolling.
- Transport and equipment have no illustration on a phone, so a low scene stands behind their title while nothing has to scroll.
- The weekly-hours illustration also hides while the field is focused.

## 7. Accessibility

- Text keeps at least 4.5:1 and graphics at least 3:1 in both appearances, which `ColorTokenTests` check from the catalog itself.
- Disabled controls are exempt, as WCAG 1.4.3 allows.
- Heights are minimums, so every control grows with Dynamic Type; at accessibility sizes the icon circles on cards and rows give their room to the text.
- Selection animates only while Reduce Motion is off.

## 8. Where the app differs from the pictures

| Difference | Reason |
|---|---|
| Letter shapes and some line breaks | The pictures use Nunito as a stand-in for SF Pro Rounded |
| Since iOS 26 Back is the system's glass circle at the system margin | It stays a system control; before iOS 26 the bar shows the flat circle from the design |
| Transport and equipment show a scene behind the title on a phone | The design leaves these two without a picture; the scene takes no height from the content |
| Four bicycle items scroll on a 390-point phone | The pictures show the three items of a car |

## 9. For a port

The [section index](README.md#what-a-port-matches) lists what a port matches and what it keeps native.
Name the tagged version of this repository the values were taken from.
