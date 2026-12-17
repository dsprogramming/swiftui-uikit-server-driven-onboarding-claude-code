# CLAUDE.md — RouteReady

The rules for every agent live in AGENTS.md, imported here so that Claude Code and other tools read one source:

@AGENTS.md

## Claude workspace

This section adds what exists only in Claude Code.

- Commands: `/status`, `/next-block`, `/start-block N`, `/check-dod N`, `/check-invariants`, `/finish-block N`, `/fix-review R3` or `/fix-review all`, and `/release-check 1.0.0`.
- Agents: `architecture-guard` and `decision-auditor` report without editing; `swift-test-writer` writes package tests; `ui-test-writer` writes end-to-end scenarios.
- Skills: `architecture-rules`, `spm-scaffold`, `swift-testing-style`, and `ui-testing`, which are the task guides listed in AGENTS.md; load the matching skill instead of reading the file by path.
- `PreToolUse` hook: `guard-bash.py` refuses commits, pushes, history rewrites, network clients, secret reads, and GitHub writes anywhere in a command chain.
- `PostToolUse` hook: autocorrect and strictly lint an edited Swift file, and say so when SwiftLint is missing.
- `Stop` hook: run the cross-file invariant guard before a task ends.
- Every hook is proved by `Scripts/test-hooks.sh`, which `Scripts/verify.sh` runs first.
- Permissions: commits, pushes, destructive Git, privilege escalation, network clients, web fetches and searches, and secret or signing-material reads are denied in `.claude/settings.json`; the Bash guard covers the chained and wrapped forms that prefix rules miss.
