---
description: Start a RouteReady work block from the recorded plan (usage — /start-block 5)
---

Start work block $ARGUMENTS.

1. Verify the previous block checklist against the repository. Report missing prerequisites instead of starting out of order.
2. Read the selected block in `docs/PLAN.md`, its checklist in `docs/DEFINITION-OF-DONE.md`, and the relevant architecture, configuration, and type-graph sections.
3. Load the relevant skill before writing:
   - `architecture-rules` for Swift types, ownership, or imports;
   - `spm-scaffold` for package manifests or Xcode structure;
   - `swift-testing-style` for package tests;
   - `ui-testing` for `RouteReadyUITests`, accessibility identifiers, or configuration fixtures.
4. Create a task list from the block scope.
5. Implement the smallest complete change while preserving the engineering constitution.
6. Run narrow checks while editing and finish with `/check-dod $ARGUMENTS`.

Never run `git commit` or `git push`; provide the command to the user.
