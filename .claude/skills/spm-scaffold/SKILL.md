---
name: spm-scaffold
description: Load before editing Package.swift, adding targets, or changing the RouteReady Xcode project layout.
---

# RouteReady SwiftPM and Xcode scaffold

## Layout

```text
RouteReady/
├── RouteReady.xcodeproj
├── RouteReady/
└── LocalPackages/
    ├── AppToolkit/
    ├── CourierOnboarding/
    └── AppComposition/
```

The application and `LocalPackages` roots use file-system synchronized Xcode groups. Source additions inside them normally do not require individual `project.pbxproj` entries.

Inside `CourierOnboarding`, preserve the responsibility folders:

```text
Sources/
├── CourierDomain/{Models,Flow,UseCases}
├── CourierData/{Loading,Mapping,Repository,Resources}
└── CourierUI/{Views,ViewModels,Presentation,Formatting}

Tests/CourierOnboardingTests/{Domain,Data,UI}
```

Prefer one primary production type per file. Keep private implementation helpers and nested identity types with their owner rather than creating artificial standalone files.

## Manifest rules

- `// swift-tools-version: 6.0`.
- Platforms are iOS 18 and macOS 15.
- Swift 6 language mode remains enabled.
- Package-to-package edges use local `.package(path:)` dependencies.
- URL dependencies are not allowed under the current decision.

## Target dependency graph

| Target | Dependencies |
|---|---|
| `DesignSystem` | none |
| `AppNavigation` | none |
| `CourierDomain` | none |
| `CourierData` | `CourierDomain` |
| `CourierUI` | `CourierDomain`, `AppNavigation`, `DesignSystem` |
| `AppComposition` | `CourierDomain`, `CourierData`, `CourierUI`, `AppNavigation` |

`CourierUI` must never gain `CourierData`; the composition target provides concrete dependencies.

## Resources

`CourierData` processes `Sources/CourierData/Resources`. `flow.json` and `config.json` are accessed through `Bundle.module`. The fallback remains compiled Swift so a missing resource cannot make fallback unavailable.

## App target

- Product name and shared scheme: `RouteReady`.
- Bundle identifier: `io.routeready.mobile`.
- App target dependency: `AppComposition` only.
- App files are limited to `AppDelegate`, `SceneDelegate`, `Info.plist`, and assets.
- `Info.plist` stays excluded from synchronized source compilation because it is passed through `INFOPLIST_FILE`.

## Tests

- `AppNavigationTests` belongs to `AppToolkit`.
- `CourierOnboardingTests` belongs to `CourierOnboarding`.
- `AppCompositionTests` belongs to `AppComposition`.
- Test helpers stay in the test target that consumes them.
- `Scripts/test.sh` tests every local package; `Scripts/test.sh --app` also builds the simulator app.

`RouteReadyUITests` is the one test target in the Xcode project rather than in a package, because XCUITest cannot live in SwiftPM. It is a `com.apple.product-type.bundle.ui-testing` target with `TEST_TARGET_NAME = RouteReady`, uses its own file-system synchronized group, and links the `CourierUI` product only to share `AccessibilityID`. It runs through `Scripts/uitest.sh`, never through `swift test`.

Its folders separate the layers a scenario passes through, and each layer may only speak to the one below it:

```text
RouteReadyUITests/
├── Tests/      scenarios in the courier's vocabulary, no XCUIElement in sight
├── Steps/      that vocabulary, implemented against pages
├── Pages/      one type per step, holding the element queries
└── Base/       ScreenPage and the XCTestCase every scenario starts from
```

A page never asserts a scenario's intent, and a test never touches an element. `ChoicePage` serves both selection steps, mirroring the single `ChoiceView` the application uses for them.
