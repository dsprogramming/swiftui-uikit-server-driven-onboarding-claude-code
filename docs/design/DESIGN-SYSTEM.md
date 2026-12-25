# Design system

The appearance of RouteReady lives in one package, `LocalPackages/DesignSystem`, and screens take it from there.
This document lists what the package holds and what a port of the app has to match; the reasons are in decision [D22](../PLAN.md#d22--the-design-system-is-its-own-package).

The source is design 5.0.
When this document and a picture disagree, the numbers here win.
The [design kit](README.md#the-design-kit) shows everything below on one sheet.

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
| `PrimaryButton` | The one action that moves forward | Enabled, disabled, pressed, in progress |
| `SecondaryButton` | An action beside it | Enabled, disabled, pressed |
| `SelectionCard` | An option or an item to confirm | Selected, not selected, pressed |
| `FormField` | A labelled input | Empty, focused, filled, with an error |
| `InfoCard` | Groups rows or tiles | — |
| `HighlightCard` | The estimate on the summary | — |
| `FeatureRow`, `SummaryRow`, `IconTile` | Content of an `InfoCard` | — |
| `NoteText` | Small print under a card | — |
| `ErrorText` | What has to be corrected, next to it | — |
| `SceneView` | The picture of a wide or a short window, and the scene behind a title | — |

## 6. How each component is built

Heights are minimums, sizes are in points, and "start" and "end" follow the reading direction.
A press lowers the opacity to 0.8.

| Component | Surface | Inside |
|---|---|---|
| `PrimaryButton` | Full width, 60 high, radius 30, `buttonPrimary`; disabled `buttonDisabled` | `button` in `buttonPrimaryText`, disabled `buttonDisabledText`; centred, padding 16 and 8; one line that may shrink to 75%; in progress it is disabled, with a spinner in `buttonDisabledText` 12 before the title |
| `SecondaryButton` | The same with `card`; disabled the same as above | `button` in `textPrimary` |
| `SelectionCard` | Full width, 92 high, radius 28, `card`; selected adds a 2-point `selectionBorder` drawn inside, whose space is always kept | Large icon circle, 14, `cardLabel` in `textPrimary` that takes the rest and wraps, 14, selection mark; 2 plus 16 at the start, 2 plus 18 at the end, 8 above and below |
| Selection mark | A circle of 26 | Selected: `accent` with the `check` icon at 26 in `buttonPrimaryText`; otherwise a 2-point ring in `radioBorder` drawn inside |
| Icon circle | 60 with a 34 icon, 44 with 26, or 34 with 21 | `icon` on `iconBackground`; selected `iconSelected` on `iconBackgroundSelected` |
| `FormField` | The surface of a selection card, with the border while focused | Label in `rowValue` 6 above; large icon circle, selected while focused, 14, value in `inputValue` with the cursor in `accent`; placeholder in `description` and `placeholder`; message is an `ErrorText`, 6 below |
| `InfoCard` | Full width, radius 28, `card` | Padding 16 at the sides, 8 above and below |
| `FeatureRow` | 60 high | Medium icon circle, 14, `rowValue` in `textPrimary` |
| `SummaryRow` | 50 high, with a 1-point `divider` under every row but the last | Small icon circle, 12, `rowLabel` in `textSecondary`, and `rowValue` in `textPrimary` at the end; the value moves under the label when both do not fit |
| `IconTile` | An equal share of the width | Medium icon circle, 6, `smallLabel` in `textPrimary`; centred, at most two lines that may shrink to 80% |
| `HighlightCard` | Full width, 112 high, radius 28, `highlight` | Caption in `cardCaption` and `highlightSecondary`, number in `bigNumber` and `highlightText`, padding 20 and 8; the `parcel` illustration at 124, 14 from the end, with the lowest 9% of it cut off by the card |
| `NoteText` | None | `note` in `textSecondary`, 4 in from both sides |
| `ErrorText` | None | `cardCaption` in `error`, 4 in from both sides; a screen reader says it when it appears or changes |

Text size changes three of them:

- Above the default size `HighlightCard` drops its illustration.
- At accessibility sizes `SelectionCard`, `FormField`, `FeatureRow`, and `SummaryRow` drop their icon circles.
- At accessibility sizes buttons and tiles wrap to as many lines as they need.

A selection changes its colours over 0.15 seconds, and at once when Reduce Motion is on.

## 7. Artwork

- `Icon` names 17 icons drawn on a 24-point grid with a 1.7 stroke, tinted by the component that shows them.
- `Illustration` names five illustrations for a phone and six parts from which `SceneView` assembles a picture of any size, with separate light and dark artwork where they differ.
- An illustration is decoration: VoiceOver skips it, and it shows only while the whole content fits beside it without scrolling.
- The files are SVG with plain shapes, strokes, and transforms, without gradients, masks, filters, or text, in [`DesignSystem.xcassets`](../../LocalPackages/DesignSystem/Sources/DesignSystem/Resources/DesignSystem.xcassets).
- Several scene parts have a `viewBox` that does not start at zero, so check them after a conversion to another format.

| Illustration | Size | Use |
|---|---|---|
| `welcome` | 390 × 300, scaled to the width | Top of Welcome |
| `service-area` | 390 × 150, scaled to the width; the upper 40 are empty | Above the button of Service area |
| `availability` | 200 × 190 | Weekly hours, and the subject `clock` of a scene |
| `parcel` | 124 × 124 | Capacity card |
| `ready` | 390 × 230, scaled to the width | Top of Ready |
| `scene-parcel`, `scene-parcel-moving` | 208 × 152 and 224 × 152 | Subjects of a scene |
| `scene-car` | 273 × 154 | Subject of a scene |
| `scene-ready` | 390 × 204 | Subject of a scene |
| `scene-skyline` | 390 × 116 | A strip of the town |
| `scene-sky` | 180 × 80 | The sun and a cloud |

## 8. How a scene is drawn

A scene fills any area, and only its subject keeps its shape.
Its reference area is 390 × 314, and the scale is the smaller of width / 390 and height / 314.
Every number below is multiplied by that scale.

1. Fill the area with `sceneSky`.
2. Put `scene-sky` in the upper end corner, 36 from both edges and never under a bar; leave it out where a title is drawn over the sky.
3. Draw the road along the lower edge, 64 high in `sceneRoad`, with a line in its middle: 4 thick, dashes of 36 and gaps of 36, round ends, `sceneRoadMarking`.
4. Repeat `scene-skyline` along the road, starting with one strip in the middle and adding the same number on both sides; for `town` the strips are 1.35 times larger.
5. Stand the subject on the road, in the middle.
6. For the parcel with icons, put a circle of 64 in `sceneBubble` with a 36 icon in `icon` on an arc around the middle of the parcel's upper edge.
   The arc reaches 118 to the sides and 62 up, and the circles are spread evenly from 10° to 170°; a single one stands at 90°.

Behind a title the same scene is low, and its sizes are fixed:

| Part | Value |
|---|---|
| Area | From the top and the sides of the window to 14 below the last line of the title |
| Scale | 0.5, without the sun |
| Road | 10 high, with a line 1 thick and dashes of 9 |
| Town | Opacity 0.45, so the words stay easy to read |
| Subject | In the middle of a strip 150 wide, 8 from the end edge |
| Title | Keeps 112 free at its end and moves up by 14, so the content stays where it is without the scene |

## 9. Accessibility

- Text keeps at least 4.5:1 and graphics at least 3:1 in both appearances, which `ColorTokenTests` check from the catalog itself.
- Disabled controls are exempt, as WCAG 1.4.3 allows.
- Heights are minimums, so every control grows with Dynamic Type; at accessibility sizes the icon circles on cards and rows give their room to the text.
- Selection animates only while Reduce Motion is off.

## 10. Where the app differs from the pictures

| Difference | Reason |
|---|---|
| Letter shapes and some line breaks | The pictures use Nunito as a stand-in for SF Pro Rounded |
| Since iOS 26 Back is the system's glass circle at the system margin | It stays a system control; before iOS 26 the bar shows the flat circle from the design |
| Transport and equipment show a scene behind the title on a phone | The design leaves these two without a picture; the scene takes no height from the content |
| Four bicycle items scroll on a phone of 390 × 844 points, and fit on one of 402 × 874 | The pictures show the three items of a car |

## 11. For a port

[PORTING.md](PORTING.md) gives the order of work and the Android names.
The [section index](README.md#what-a-port-matches) lists what a port matches and what it keeps native.
