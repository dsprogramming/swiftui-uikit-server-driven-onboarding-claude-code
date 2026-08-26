---
description: Report RouteReady status, verification gaps, and the next concrete action
---

Report the current RouteReady state factually.

1. Read the work blocks in `docs/PLAN.md` and their criteria in `docs/DEFINITION-OF-DONE.md`.
2. Inspect `git status --short`, `git log --oneline`, package manifests, sources, tests, scripts, documents, `.claude/`, and the Xcode project.
3. Run read-only or verification commands needed to distinguish implemented work from claims in documentation.
4. Report:
   - last complete block and any gaps;
   - current or next block and its remaining criteria;
   - relevant decisions, deferred triggers, or product assumptions;
   - the exact first action.

Keep the result concise. Never change repository state merely to report status.
