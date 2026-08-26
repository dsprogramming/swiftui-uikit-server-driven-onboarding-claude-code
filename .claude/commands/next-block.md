---
description: Find the first incomplete RouteReady work block and continue it
---

Continue RouteReady from its actual repository state.

1. Read the block table in `docs/PLAN.md` and checklists in `docs/DEFINITION-OF-DONE.md`.
2. Inspect `git status`, `git log`, package manifests, sources, tests, scripts, documents, and the Xcode project. Do not infer completion from conversation memory or the status table alone.
3. Select the first block whose checklist is incomplete. Resume partial work without recreating completed work.
4. Announce the block and evidence in one sentence.
5. Follow `.claude/commands/start-block.md` for that block.

If all blocks are complete, run the release-readiness checklist and report remaining manual items. Never commit or push.
