# Bringing the design to another platform

This is the order of work for a port, with the Android names for each part.
The values are not repeated here; every step says which document holds them.

## 1. Before you start

- Behavior, copy, navigation, validation, and test identifiers do not change: design 5.0 is a new appearance of the same flow.
- Read [DESIGN-SYSTEM.md](DESIGN-SYSTEM.md) and [ADAPTIVE-LAYOUT.md](ADAPTIVE-LAYOUT.md) once, and keep [SCREENS.md](SCREENS.md) open while you build a screen.
- The design is newer than tag `v0.0.2`.
  Take it from the next tag, or from one named commit until that tag exists, and record which one in the port.
- One point is one dp for distances, and one sp for text.
- When a picture and a number disagree, the number wins.

## 2. Order of work

| Step | What to build | Values | Done when |
|---|---|---|---|
| 1 | Colours, text styles, distances, radii, and sizes, under the same names | [Design system, 2 to 4](DESIGN-SYSTEM.md#2-colours) | A test compares every value with the tables, in light and dark |
| 2 | Icons and illustrations, light and dark | [Artwork](DESIGN-SYSTEM.md#7-artwork) | Every file of the table is there under the same name |
| 3 | The components, each with a preview of every state | [How each component is built](DESIGN-SYSTEM.md#6-how-each-component-is-built) | The previews match the [design kit](README.md#the-design-kit) |
| 4 | The scene | [How a scene is drawn](DESIGN-SYSTEM.md#8-how-a-scene-is-drawn) | Six subjects look right in a wide, a tall, and a low area |
| 5 | The plan of a screen, as a pure function | [The decision, step by step](ADAPTIVE-LAYOUT.md#5-the-decision-step-by-step) | Tests cover the four arrangements and the limits of every picture |
| 6 | One scaffold that measures the content and draws the plan | The same | A window that changes size keeps the step, the text, and the focus |
| 7 | The seven screens and the loading screen | [Screens](SCREENS.md) | The existing behavior tests pass without a change |
| 8 | The app icon and the launch screen | [Section 5](#5-app-icon-and-launch-screen) | Both show in light and dark |

Steps 1 to 4 do not touch the screens, so each can be a change of its own.

Three rules save the most time:

1. A screen states no colour, size, or distance of its own; it only names components and tokens.
2. The plan is computed from the window and from the measured heights of the content and the buttons, never from the previous plan, so it cannot jump between two answers.
3. A picture is decoration: it is the first thing to go when space is short, and a screen reader never hears about it.

## 3. Android

| Part | On Android |
|---|---|
| Colours | A class with the 24 screen tokens in a `CompositionLocal`, with a light and a dark instance; dynamic colour stays off |
| Material roles | `background` is `background`, `card` is `surface`, `textPrimary` is `onBackground` and `onSurface`, `textSecondary` is `onSurfaceVariant`, `buttonPrimary` is `primary`, `buttonPrimaryText` is `onPrimary`, `divider` is `outlineVariant`, `icon` is `error` |
| Font | SF Pro Rounded belongs to Apple platforms, so take Nunito, which the pictures use as its stand-in, in weights 400, 700, and 800 |
| Text styles | `fontSize`, `lineHeight`, and `letterSpacing` in sp, with the line centred in its height and without extra font padding |
| Icons | Vector drawables, tinted by the component |
| Illustrations | Vector drawables under one name, the dark one in `drawable-night` |
| Regular width | At least 600 dp wide and 480 dp high |
| Insets | Edge to edge, with the safe drawing insets for `insets` and the keyboard inset for a smaller safe height |
| Fold across the screen | The upper edge of a half-opened horizontal `FoldingFeature` |
| Larger text | `LocalDensity.fontScale`: above 1.0 where this section says "above the default size", and from 1.5 where it says "accessibility sizes" |
| Reduce Motion | An animator duration scale of 0 |
| Number keyboard | `KeyboardType.Decimal`; the docked keyboard of an iPad has no counterpart |
| Back | The platform's own top bar and gesture, with the title 24 below the 44-point control, not below the bar |
| Selected card | The state "selected" on the whole card, and the picture and the icons without a description |

The limit of 1.5 lies between the largest ordinary text size of iOS, which is 1.35 of the default, and the first accessibility size, which is 1.65.

## 4. Web and desktop

- The arrangement depends on the browser window, with the same limits in CSS pixels.
- Tokens become custom properties with the same names, and the dark values apply under `prefers-color-scheme: dark`.
- The SVG files are used as they are; an icon takes its colour from `currentColor`.
- Hover and keyboard focus are native additions, and focus must stay visible.

## 5. App icon and launch screen

| Asset | File | Note |
|---|---|---|
| Icon, light, dark, and single-colour | [`AppIcon.appiconset`](../../RouteReady/Assets.xcassets/AppIcon.appiconset) | Whole pictures of 1024 × 1024 with square corners |
| Launch, phone | [`launch-light.svg` and `launch-dark.svg`](../../RouteReady/Assets.xcassets/LaunchIllustration.imageset) | 390 × 844, filling the screen, without text |
| Launch, wide | `launch-wide-light.svg` and `launch-wide-dark.svg` in the same folder | 1400 × 1400, cropped to the window |

Android draws the icon from separate layers, which the design does not deliver.
Make the foreground from [`parcel.svg`](../../LocalPackages/DesignSystem/Sources/DesignSystem/Resources/DesignSystem.xcassets/Illustrations/parcel.imageset/parcel.svg) inside the safe zone, and the background from `launchBackground`.
Since Android 12 the system shows only an icon on a colour while an app starts, so use the same foreground on `launchBackground`.

## 6. Checklist

- [ ] Every token has the same name and value in light and dark.
- [ ] No screen states a raw colour, size, or distance.
- [ ] Every component has a preview of each state in light, dark, and large text.
- [ ] The seven screens match [SCREENS.md](SCREENS.md) in one column, light and dark.
- [ ] The four arrangements match the pictures of a short window, a tablet in landscape, and a tablet in portrait.
- [ ] A list too long for the window scrolls under buttons that stay in place.
- [ ] At the largest text size every option and every button can be reached.
- [ ] Turning, resizing, and folding keep the step, the answers, and the text being typed.
- [ ] The behavior tests and test identifiers are the ones from before the design.
