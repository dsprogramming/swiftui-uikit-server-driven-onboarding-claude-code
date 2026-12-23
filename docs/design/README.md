# Design

This section describes how RouteReady looks and how it adapts to the size of a window.
The iOS app is the reference; a port to another platform reads this section, takes the same names and values, and names the version it took them from.

| Document | Answers |
|---|---|
| [DESIGN-SYSTEM.md](DESIGN-SYSTEM.md) | Which colours, text styles, distances, icons, illustrations, and components exist, and what their values are |
| [ADAPTIVE-LAYOUT.md](ADAPTIVE-LAYOUT.md) | How a screen arranges the same content on a phone, a folding phone, a tablet, and a desktop window |

The reasons behind both are decisions [D22](../PLAN.md#d22--the-design-system-is-its-own-package) and [D23](../PLAN.md#d23--the-window-decides-the-layout).

## Where the design comes from

The source is design 5.0: a specification, pictures of every screen, icons, and illustrations.
The pictures below are reduced copies kept as a reference.
When a picture and a document of this section disagree, the document wins.

| Phone, light | Phone, dark |
|:---:|:---:|
| ![All phone screens, light](images/mockup-all-screens-light.jpg) | ![All phone screens, dark](images/mockup-all-screens-dark.jpg) |

| Folding phone, closed | Folding phone, open |
|:---:|:---:|
| ![Closed folding phone](images/mockup-duo-closed-light.jpg) | ![Open folding phone](images/mockup-duo-open-light.jpg) |

| Tablet, landscape | Tablet, portrait |
|:---:|:---:|
| ![Tablet in landscape](images/mockup-ipad-landscape-light.jpg) | ![Tablet in portrait](images/mockup-ipad-portrait-light.jpg) |

| Open folding phone, dark | Tablet in landscape, dark | The sizes side by side |
|:---:|:---:|:---:|
| ![Open folding phone, dark](images/mockup-duo-open-dark.jpg) | ![Tablet in landscape, dark](images/mockup-ipad-landscape-dark.jpg) | ![Every window size on one scale](images/mockup-size-comparison.jpg) |

## What a port matches

| Match exactly | Keep native |
|---|---|
| Token names and values, in light and dark | The font: SF Pro Rounded on Apple platforms, the platform's own choice elsewhere |
| Component sizes, states, and order on the screen | The Back control and its gesture |
| Copy, step order, and validation, which [TESTING.md](../TESTING.md#2-behavior-coverage) lists as behaviors | Touch, focus, and hover feedback |
| Icons and illustrations, as the vector files in `DesignSystem.xcassets` | The minimum touch target, when it is larger than the design's |
| The four arrangements and the rule that chooses one | The way the platform measures a window |

## Which platform uses which arrangement

| Platform | Window | Arrangement |
|---|---|---|
| iPhone, Android phone, mobile browser | Narrow and at least 700 high | Column |
| iPhone SE, closed iPhone Duo, a small browser window | Narrow and lower than 700 | Short column |
| Open iPhone Duo, iPad or Android tablet in landscape, desktop browser | Wide and wider than tall | Split |
| iPad or Android tablet in portrait, open iPhone Duo held upright | Wide and taller than wide | Stacked |

iOS is implemented.
The Android and web windows in this table are the plan for the ports, not a description of what they do today.
