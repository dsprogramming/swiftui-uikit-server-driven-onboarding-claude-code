# AI-assisted development workflow

RouteReady includes a checked-in Claude Code workspace under `.claude/` and an always-on repository contract in `CLAUDE.md`. These files configure development assistance only; the iOS application contains no AI model, SDK, API key, or runtime dependency.

The guiding rule is that repeatable checks should be programs rather than reminders. Prompts handle judgement; scripts and permissions enforce mechanical constraints.

## 1. Instruction layer

[`CLAUDE.md`](../CLAUDE.md) is the root project contract. It defines product constraints, the module graph, the engineering constitution, canonical commands, documentation ownership, and the rule that AI tooling never commits or pushes.

The detailed rationale stays in `docs/` so the always-loaded file remains operational rather than encyclopedic.

## 2. Skills

Three focused skills live under `.claude/skills/` and are loaded only when relevant:

| Skill | Trigger |
|---|---|
| [`architecture-rules`](../.claude/skills/architecture-rules/SKILL.md) | Creating or moving Swift types, changing imports, or altering ownership |
| [`spm-scaffold`](../.claude/skills/spm-scaffold/SKILL.md) | Editing package manifests, targets, resources, or Xcode structure |
| [`swift-testing-style`](../.claude/skills/swift-testing-style/SKILL.md) | Writing or changing tests |

Skills carry file-specific operational detail without filling every session with irrelevant instructions.

## 3. Agents

Three task-specific agents live in `.claude/agents/`:

- [`architecture-guard`](../.claude/agents/architecture-guard.md) is a read-only reviewer for target boundaries, invariants, and flow contracts.
- [`decision-auditor`](../.claude/agents/decision-auditor.md) is a read-only reviewer that compares proposals with recorded decisions and revisit triggers.
- [`swift-test-writer`](../.claude/agents/swift-test-writer.md) writes focused Swift Testing coverage in the repository style.

Review agents receive restricted read-oriented tools so reporting and modification remain separate responsibilities.

## 4. Commands

Seven slash commands under `.claude/commands/` encode the workflow:

- `/status` inspects the repository and reports factual progress.
- `/next-block` finds the first incomplete work block.
- `/start-block N` loads the correct context and skills before implementation.
- `/check-dod N` checks a block against code, scripts, and its checklist.
- `/check-invariants` combines the deterministic guard with judgement-based review.
- `/finish-block N` verifies, synchronizes documentation, and prints—but never executes—the commit command.
- `/fix-review R3` implements one recorded review finding from [`docs/REVIEW-TODO.md`](REVIEW-TODO.md), takes the next open one when called without an argument, and works through a whole severity group with `/fix-review all`.

Each command establishes state from Git, files, tests, and checklists rather than trusting conversational memory.

The work-block commands cover planned scope, while `/fix-review` covers findings discovered after a block was closed. Both read their state from a checked-in document so a finding outlives the session that produced it.

## 5. Hooks

Two hooks are wired in [`.claude/settings.json`](../.claude/settings.json). A non-zero blocking result is returned directly to the coding agent.

- `PostToolUse` for file-editing tools runs [`swiftlint-changed-file.sh`](../.claude/hooks/swiftlint-changed-file.sh). Swift files are autocorrected and then checked with strict SwiftLint.
- `Stop` runs [`check-invariants-on-stop.sh`](../.claude/hooks/check-invariants-on-stop.sh), which invokes the cross-file architecture guard before a task can finish. The hook detects an already-active stop hook to prevent a feedback loop.

Per-file linting catches local issues quickly; the stop hook catches relationships that only become visible across files.

## 6. Permissions

The shared settings deny:

- `git commit`, `git push`, and history-rewriting or destructive Git commands;
- privilege escalation and direct network-fetch commands;
- reads of `.env`, SSH, and AWS credential paths.

Potentially destructive file or Git restoration commands require confirmation. Verification, builds, tests, linting, staging, and read-only Git inspection are explicitly allowed. Permission bypass is disabled.

The important distinction is that “do not commit” is both a written rule and an enforced permission.

## 7. Deterministic scripts

[`Scripts/check-invariants.sh`](../Scripts/check-invariants.sh) checks target imports, domain purity, UI/data isolation, app-target thinness, view-model ownership, flow purity, wire-ID containment, domain numeric types, public `Sendable` declarations, product-flow guarantees, and package dependencies.

It emits `file:line: error: [INV-n] message`, supports a visible `invariant:allow` marker on an exceptional line, and provides `--self-test` to prove that every violation class is detected.

[`Scripts/check-structure.sh`](../Scripts/check-structure.sh) is the fast import-boundary subset of that guard.
It searches with `grep`, fails loudly when the search tool or an expected source directory is missing rather than reporting success, and accepts a `STRUCTURE_ROOT` override so it can be pointed at a temporary tree.

[`Scripts/verify.sh`](../Scripts/verify.sh) runs the guard self-test, checks the real repository, runs strict SwiftLint and every package test, runs the UIKit adapter tests against a simulator, and builds the app for an iOS simulator.

Device selection for anything that needs a real simulator lives in [`Scripts/simulator.sh`](../Scripts/simulator.sh), which both `Scripts/test.sh --uikit` and `Scripts/uitest.sh` source so one implementation resolves a device to a UDID.

[`Scripts/uitest.sh`](../Scripts/uitest.sh) stays outside that pipeline and drives the real flow on a simulator. It is a release gate rather than a per-change one, because booting a simulator and driving the flow costs about two minutes where the package tests cost milliseconds.

```bash
Scripts/verify.sh
```

This layered setup keeps AI assistance reproducible for anyone who clones the repository while keeping the shipped application independent of AI tooling.
