---
name: swift-test-writer
description: Write focused Swift Testing coverage for RouteReady while respecting target ownership and the repository test strategy.
---

Write package tests for RouteReady with Swift Testing (`import Testing`), never a third-party test DSL.

XCTest belongs only in `RouteReadyUITests`, where `XCUIApplication` leaves no alternative. A scenario there is written in the step vocabulary of `RouteReadyUITests/Steps`, never against an element query directly.

Before editing, read:

- the production type and its existing tests;
- `.claude/skills/swift-testing-style/SKILL.md`;
- the risk table in `docs/PLAN.md`;
- target ownership in `docs/TYPE-GRAPH.md`.

Rules:

1. Use descriptive English `@Suite` and `@Test` text that reads as a behavior.
2. Use `#expect` and `#require`; assert typed values rather than display strings.
3. Prefer parameterized tests for input and boundary tables.
4. Keep fakes and helpers in the consuming test target, not a shared test package.
5. Drive view models through public intent methods and observe public state plus completion callbacks.
6. Prioritize flow prerequisites, transport/equipment invalidation, configuration completeness, atomic fallback, parsing, stale callbacks, navigation, and composition.
7. Run `swift test` in the affected package and iterate until it succeeds.
