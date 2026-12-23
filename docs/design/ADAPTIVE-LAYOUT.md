# Adaptive layout

A screen has one set of content and four arrangements of it.
The window decides which one applies, so the same rules cover a phone, a folding phone, a tablet, a resized window, and a desktop browser.

## 1. Rules

1. The arrangement depends on the size of the window, never on the device model or the orientation.
2. Controls keep their size everywhere; the picture and the empty space grow.
3. A window that changes size keeps the step, the answers, and the text being typed.
4. Content that does not fit scrolls under buttons that stay in place, and the picture is the first thing to go.
5. Every edge has its own inset, because a bar or a camera may stand on one side alone.
6. At accessibility text sizes every window uses one column without a picture, because the words need the width; the title keeps the size of its window.

## 2. The four arrangements

| Arrangement | Condition | What changes |
|---|---|---|
| Column | Compact width, height of 700 or more | The base layout |
| Short column | Compact width, height under 700 | Two buttons share a line up to the default text size, and Welcome shows a lower picture |
| Split | Regular width, wider than tall | Title and picture on the leading half, controls and buttons centred on the trailing half |
| Stacked | Regular width, taller than wide | Picture across the top, a centred column under it |

`ScreenLayout` in `DesignSystem` holds this table and the sizes below.
`ScreenPlan` in `CourierUI` adds what a step shows and how much space its content needs, and decides the picture, the title, and the buttons in one place.
`OnboardingScaffold` measures the content and draws the plan for every screen.
A plan never depends on the previous one, so the same window and the same content always give the same screen.

[SCREENS.md](SCREENS.md) shows every step in each of them.

### Outside Apple platforms

Compact and regular width are Apple's names.
A port takes a window as regular when it is at least 600 wide and at least 480 high, in dp on Android and in CSS pixels on the web.
Android's own window size classes use the same two numbers.

## 3. Sizes

A window is roomy when its shorter side is 700 or more, which separates a tablet from an open folding phone.

| | Column | Short column | Split | Split, roomy | Stacked | Stacked, roomy |
|---|---|---|---|---|---|---|
| Title | `screenTitle` 34 | `screenTitle` 34, or `screenTitleSmall` 30 on the completion screen | `screenTitleMedium` 36 | `screenTitleExtraLarge` 46 | `screenTitleMedium` 36 | `screenTitleLarge` 44 |
| Description | `description` 18 | `description` 18 | `description` 18 | `descriptionLarge` 20 | `description` 18 | `descriptionLarge` 20 |
| Widest content | 520 | 520 | 440 | 440 | 520 | 520 |
| Side margin | 24 | 24 | 36 beside the middle and at the edge | 36 | 24 | 24 |
| Leading edge of the title | 24 | 24 | 40 | 56 | The content column | The content column |
| Buttons | 16 above the safe area | 16 above the safe area | 24 after the content, or 16 above the safe area when the list is too long | The same | 16 above the safe area | 48 above the safe area |

The picture of a stacked screen takes the height the controls leave, from 22% to 39% of the window.

## 4. Pictures

A wide window has room for a picture of any shape, so `SceneView` assembles one: sky, town, road, and a subject.

| Step | Subject |
|---|---|
| Welcome | The parcel on the move |
| Transport | The car, or the parcel with the icon of the chosen bicycle or scooter |
| Equipment | The parcel with an icon for every required item |
| Service area | The town |
| Weekly hours | The clock |
| Plan | The parcel |
| Ready | The parcel with a check mark |

A column shows the finished illustrations of the phone design instead, as [DESIGN-SYSTEM.md](DESIGN-SYSTEM.md#7-artwork) describes.
Transport and equipment have none, so in a column the scene of the step stands behind the title, with its subject at the trailing edge and a road under the last line.
It shows only while the content fits without scrolling, and never in a short column or above the default text size, where the words would run into the subject.
The subtitle stays under the road, where it is easy to read.
Pictures are decoration, and VoiceOver skips them.

## 5. The decision, step by step

`ScreenPlan` is a pure function, and a port can write the same one.

**Input:** the window, its insets, the fold if there is one, whether the width is regular, the text size, the step, and two measured heights.
The height of the content covers the title, the description, and the content without the space above them; beside a picture it covers the content alone.
The height of the buttons covers the buttons alone.

1. **Arrangement.** Regular width below the accessibility text sizes gives split for a window wider than tall, and stacked otherwise.
   Everything else gives one column, which is short under a height of 700.
2. **Needed height.** Add the title space, the content, 12, the buttons, and the space under the buttons.
3. **Free height.** Subtract it from the safe height, which the keyboard also makes smaller.
   Until both heights are measured nothing is free, so no picture appears and then leaves.
4. **Picture of one column.** Each shows only within its limit:

| Picture | Shows when | Height |
|---|---|---|
| Under the status bar | The free height plus the top inset holds all of it | Its own |
| The scene in its place | The same space is at least 140 | That space, up to 188 |
| Above the title | The free height holds 60% of it | The free height, up to its own |
| Above the buttons | The free height holds it without its empty top, plus 12 and 16 | Its own, 24 above the buttons |
| In the free space | The free height holds it plus 16 on both sides | Its own, in the middle |
| Behind the title | The arrangement is a column, not a short one, the text is not above the default size, and nothing scrolls | Up to 14 below the title |

5. **Picture of a wide window.** Split gives it the leading half.
   Stacked gives it the free height, measured from the top of the window and kept between 22% and 39% of it; a fold across the screen replaces that height.
6. **Buttons.** They stay at the bottom while the content scrolls above them.
   In split they follow the content, 24 below it, and the two stand in the middle of the height; when the content, the buttons, and 48 no longer fit, they stay at the bottom too.
   Two buttons share a line in a short column up to the default text size.
7. **Title space.** 24, or 18 on the plan, below the Back control; 24 below a picture across the top, and 14 below one above the title.
   In a short column the title of Ready is `screenTitleSmall`; every other title follows the table of sizes above.

The title keeps its reserved width whether the scene behind it shows or not, because it would otherwise wrap differently and change the answer.

## 6. A folding phone

<img src="../images/duo-open.png" width="430" alt="Equipment step on an open iPhone Duo: the parcel with three items on the left, the list on the right">

- The split follows the middle of the window, which is where the device folds, and keeps 36 points clear on both sides.
- While the device is partly folded across the screen, the picture of a stacked screen ends at the fold, so no control crosses it.
- Back is a system bar item, and the system moves it to the side of the screen by itself.
- The app declares portrait only for iPhone, and an open iPhone Duo still turns, because the system does not apply the lock to the inner screen.

## 7. A tablet

- All four orientations and every window size are supported.
- The number pad of an iPad opens in a popover that swallows the first tap outside it, so the hours field uses the docked keyboard with numbers there.

## 8. Where the app differs from the pictures

| Difference | Reason |
|---|---|
| The car is redrawn as a vector from its picture | The design delivers it only inside pictures of whole screens |
| Bicycle and scooter show the parcel with their icon | The design draws only the car |
| The controls of an open folding phone are about 355 wide instead of 347 | The real safe area differs from the estimate in the mockup |

## 9. How it is checked

`ScreenLayoutTests` pin the arrangement, the title size, and the picture height for every window of the table, and the exact height at which the buttons beside a picture become fixed.
`ScreenPlanTests` pin which picture shows in one column and in a wide window, the least free height that keeps each illustration, and where the title and the buttons go.
`testTurningTheDeviceKeepsTheStepAndItsAnswer` turns a device in the middle of the flow.
`testBuildsAPlanFromWelcomeToSummary` looks for the colour of the parcel in a screenshot of Welcome, because a picture is hidden from accessibility and could otherwise disappear unnoticed.
`testALongListFromTheConfigurationScrollsUnderAPinnedContinue` scrolls through the longest list a configuration can hold.
Folding has no automated test, because XCTest cannot move the hinge; check it by hand in the iPhone Duo simulator.
