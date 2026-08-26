---
description: Verify a RouteReady work block against its Definition of Done (usage — /check-dod 5)
---

Verify block $ARGUMENTS against `docs/DEFINITION-OF-DONE.md`.

1. Run `Scripts/verify.sh`. Do not continue with a failing verification.
2. Check every item in the block checklist against the actual repository using file and command evidence.
3. Review explicit `Sendable` conformance and every `invariant:allow` marker because those require judgement.
4. Confirm the relevant architecture, configuration, plan, type graph, and workflow documentation still match the code.
5. Report `criterion | PASS/FAIL | evidence`.
6. Fix failures when the task authorizes implementation, then rerun the affected checks.

Never declare the block complete with a remaining failure. Never commit or push.
