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
    ├── DesignSystem/
    ├── CourierOnboarding/
    └── AppComposition/
```

The application and `LocalPackages` roots use file-system synchronized Xcode groups. Source additions inside them normally do not require individual `project.pbxproj` entries.

Inside `CourierOnboarding`, preserve the responsibility folders:

```text
Sources/
├── CourierDomain/{Flow,UseCases}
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
| `AppComposition` | `CourierDomain`, `CourierData`, `CourierUI`, `AppNavigation`, `DesignSystem` |

`CourierUI` must never gain `CourierData`; the composition target provides concrete dependencies.

## Resources

`CourierData` processes `Sources/CourierData/Resources`. `flow.json` is accessed through `Bundle.module`. It is a copy from `server-driven-app-contracts`, made by `Scripts/update-specification.sh`, and it is also the fallback, so a package test reads it and fails when it is missing or broken.

`DesignSystem` processes `Sources/DesignSystem/Resources`, which holds its asset catalog. The app icon, accent colour, and launch artwork stay in the app target, because the system reads them from the main bundle.

## App target

- Product name and shared scheme: `RouteReady`.
- Bundle identifier: `io.routeready.mobile`.
- App target dependency: `AppComposition` only.
- App files are limited to `AppDelegate`, `SceneDelegate`, `Info.plist`, `LaunchScreen.storyboard`, and assets.
- `Info.plist` stays excluded from synchronized source compilation because it is passed through `INFOPLIST_FILE`.

## Tests

- `AppNavigationTests` belongs to `AppToolkit`.
- `DesignSystemTests` belongs to `DesignSystem`.
- `CourierOnboardingTests` belongs to `CourierOnboarding`.
- `AppCompositionTests` belongs to `AppComposition`.
- Test helpers stay in the test target that consumes them.
- `Scripts/test.sh` tests every local package; `Scripts/test.sh --app` also builds the simulator app.

`RouteReadyUITests` is the one test target in the Xcode project rather than in a package, because XCUITest cannot live in SwiftPM. It is a `com.apple.product-type.bundle.ui-testing` target with `TEST_TARGET_NAME = RouteReady`, uses its own file-system synchronized group, and links two package products: `CourierUI` for `AccessibilityID` and `CourierData` for the name of the launch variable that replaces the flow. JSON files in its group become bundle resources without a project entry. It runs through `Scripts/uitest.sh`, never through `swift test`.

Its internal layering and rules live in `.claude/skills/ui-testing/SKILL.md`.
