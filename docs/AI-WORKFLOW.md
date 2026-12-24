# AI-assisted development workflow

RouteReady includes an agent-neutral repository contract in `AGENTS.md`, a checked-in Claude Code workspace under `.claude/`, and `CLAUDE.md`, which joins the two. These files configure development assistance only; the iOS application contains no AI model, SDK, API key, or runtime dependency.

The guiding rule is that repeatable checks should be programs rather than reminders. Prompts handle judgement; scripts and permissions enforce mechanical constraints.

## 1. Instruction layer

[`AGENTS.md`](../AGENTS.md) is the root project contract for any coding agent. It defines product constraints, the module graph, the engineering constitution, canonical commands, documentation ownership, the task guides, and the rule that AI tooling never commits or pushes.

[`CLAUDE.md`](../CLAUDE.md) imports it with `@AGENTS.md` and adds only the Claude Code workspace: commands, subagents, skills, hooks, and permissions. One source means a rule cannot be updated for one tool and forgotten for another.

`AGENTS.md` also says plainly what changes under another agent: the hooks and permissions in `.claude/settings.json` do not run there, so it must run `Scripts/verify.sh` itself, and the scripts remain the one enforcement every agent meets.

The detailed rationale stays in `docs/` so the always-loaded file remains operational rather than encyclopedic.

## 2. Skills

Four focused skills live under `.claude/skills/` and are loaded only when relevant:

| Skill | Trigger |
|---|---|
| [`architecture-rules`](../.claude/skills/architecture-rules/SKILL.md) | Creating or moving Swift types, changing imports, or altering ownership |
| [`spm-scaffold`](../.claude/skills/spm-scaffold/SKILL.md) | Editing package manifests, targets, resources, or Xcode structure |
| [`swift-testing-style`](../.claude/skills/swift-testing-style/SKILL.md) | Writing or changing package tests |
| [`ui-testing`](../.claude/skills/ui-testing/SKILL.md) | Writing or changing `RouteReadyUITests`, an accessibility identifier, or a configuration fixture |

Skills carry file-specific operational detail without filling every session with irrelevant instructions.

## 3. Agents

Four task-specific agents live in `.claude/agents/`:

- [`architecture-guard`](../.claude/agents/architecture-guard.md) reviews target boundaries, invariants, and flow contracts. It has Bash only to run `git diff` and the guard scripts, and its instructions forbid any command that writes.
- [`decision-auditor`](../.claude/agents/decision-auditor.md) compares proposals with recorded decisions and revisit triggers, with read and search tools only.
- [`swift-test-writer`](../.claude/agents/swift-test-writer.md) writes package tests with Swift Testing.
- [`ui-test-writer`](../.claude/agents/ui-test-writer.md) writes end-to-end scenarios through the scenario, step, and page layers, and is not done until `Scripts/uitest.sh` passes.

Reviewers report and writers write, so a finding and its fix are never the same agent's unchecked decision.
The one reviewer with Bash is limited by its instructions, not by a tool restriction; that difference is stated here rather than hidden behind the word read-only.

## 4. Commands

Eight slash commands under `.claude/commands/` encode the workflow:

- `/status` inspects the repository and reports factual progress.
- `/next-block` finds the first incomplete work block.
- `/start-block N` loads the correct context and skills before implementation.
- `/check-dod N` checks a block against code, scripts, and its checklist.
- `/check-invariants` combines the deterministic guard with judgement-based review.
- `/finish-block N` verifies, synchronizes documentation, and prints—but never executes—the commit command.
- `/release-check 1.0.0` runs both suites, walks the release-readiness checklist with evidence, confirms that quoted counts match the runs, and prints the tag command without running it.
- `/fix-review R3` implements one recorded review finding from [`docs/REVIEW-TODO.md`](REVIEW-TODO.md), takes the next open one when called without an argument, and works through a whole severity group with `/fix-review all`.

Each command establishes state from Git, files, tests, and checklists rather than trusting conversational memory.

The work-block commands cover planned scope, while `/fix-review` covers findings discovered after a block was closed. Both read their state from a checked-in document so a finding outlives the session that produced it.

## 5. Hooks

Three hooks are wired in [`.claude/settings.json`](../.claude/settings.json). A blocking result is returned directly to the coding agent with its reason.

- `PreToolUse` for Bash runs [`guard-bash.py`](../.claude/hooks/guard-bash.py). It reads the whole command line and refuses commits, pushes, history rewrites, skipped Git hooks, network clients and network one-liners, secret and signing-material reads, GitHub writes, and `sudo`, wherever they appear in a chain or behind a wrapper such as `bash -c`, `env`, or `git -C`.
- `PostToolUse` for file-editing tools runs [`swiftlint-changed-file.sh`](../.claude/hooks/swiftlint-changed-file.sh). Swift files are autocorrected and then checked with strict SwiftLint; when SwiftLint is missing, the hook tells the agent so instead of passing silently.
- `Stop` runs [`check-invariants-on-stop.sh`](../.claude/hooks/check-invariants-on-stop.sh), which invokes the cross-file architecture guard before a task can finish. The hook detects an already-active stop hook to prevent a feedback loop.

Per-file linting catches local issues quickly; the stop hook catches relationships that only become visible across files; the command guard runs before anything happens at all.

[`Scripts/test-hooks.sh`](../Scripts/test-hooks.sh) proves all three by sending each the payload Claude Code would send, in a scratch tree whose outcome is known. `guard-bash.py --self-test` adds 36 commands it must refuse and 22 it must allow, and fails if any rule has no refused example. It also reads `.claude/settings.json` and fails when the sandbox switches, the empty network allow list, the three write exceptions, or the `rsync`, `*.pem`, and `*.key` deny entries disappear. `Scripts/verify.sh` runs the hook test first, so a hook that stopped guarding fails verification rather than a session.

## 6. Permissions

The shared settings deny:

- `git commit`, `git push`, and history-rewriting or destructive Git commands;
- privilege escalation, `rsync`, and the common network clients;
- the `WebFetch` and `WebSearch` tools, because the project works offline under decision D11;
- reads of `.env`, SSH, AWS, GnuPG, and `.netrc` credentials, and of signing material.

Potentially destructive file or Git restoration commands require confirmation. Verification, builds, tests, linting, staging, and read-only Git inspection are explicitly allowed. Permission bypass is disabled.

Permission rules match the start of a command, so they are paired with the `PreToolUse` guard, which matches anywhere in it.
Together they are defence in depth for a cooperative agent: a program determined to reach the network can always find a spelling neither recognizes, so the permission lists and the guard are the second line behind the Bash sandbox in section 7.

The important distinction is that “do not commit” is a written rule, an enforced permission, a hook, and a test of that hook.

## 7. What is enforced, and where

| Mechanism | Claude Code | Codex | A person without an agent | CI |
|---|---|---|---|---|
| `permissions` and Claude hooks | ✅ | ❌ | ❌ | ❌ |
| `.codex/rules` and Codex hooks | ❌ | ✅ | ❌ | ❌ |
| Bash sandbox | ✅, except the excluded simulator-test wrappers | ✅, from the developer's configuration | ❌ | ❌ |
| Scripts (`verify.sh`, `uitest.sh`) | ✅ | ✅ | ✅ | ✅ |

The shared gate is the scripts and CI; hooks only return an error to the agent earlier.

An allow list of commands is not an isolation boundary.
Allowed commands such as `xcodebuild` and `swift test` execute code the agent can edit itself: a build phase in the Xcode project or a test.
The Bash sandbox is therefore the main isolation and the permission lists are the second line.
The committed `.claude/settings.json` sets `sandbox.enabled` to `true`, `sandbox.allowUnsandboxedCommands` to `false`, and `sandbox.failIfUnavailable` to `true`, and leaves `sandbox.network.allowedDomains` empty.
A Claude Code session in this repository refuses Bash commands when the sandbox cannot run, instead of running them unsandboxed.

The committed file also names `sandbox.network.strictAllowlist: true`, but the setting's documented scope is user or managed: the repository cannot turn it on.
A developer who wants a host outside the empty allow list refused rather than prompted sets it in `~/.claude/settings.json`.
Without it, the default permission mode asks before a command reaches a host outside the list.

The sandbox is not a security boundary.
Read, Edit and Write, hooks, and MCP servers run outside it, and environment variables and the Keychain are not isolated.
The `permissions.deny` rules for secret reads stay mandatory, and a real boundary is a virtual machine or container without access to the person's keys.
The `/sandbox` command saves a choice in `.claude/settings.local.json` for one developer; the committed `.claude/settings.json` is the shared policy.
For Codex, the developer sets `sandbox_mode = "workspace-write"` with the network disabled in their own configuration, and `AGENTS.md` states that expected mode.

### Sandbox exceptions

The sandbox lets Bash write inside the working directory and `$TMPDIR` by default.
`Scripts/verify.sh` and `Scripts/uitest.sh` need three more paths, each listed in `sandbox.filesystem.allowWrite` with its reason:

| Path | Why |
|---|---|
| `~/Library/Developer` | Xcode's DerivedData and the CoreSimulator device state that `xcodebuild` and `xcrun simctl` write |
| `~/Library/Caches/org.swift.swiftpm` | SwiftPM's package cache, written by `swift test` |
| `~/Library/org.swift.swiftpm` | SwiftPM's manifest configuration and security cache |

The simulator tests also need the CoreSimulator XPC services, so `sandbox.network.allowMachLookup` lists `com.apple.CoreSimulator.*`.

Three commands are listed in `sandbox.excludedCommands` because their `xcodebuild test` step needs a pseudo-terminal, which the macOS sandbox in Claude Code does not allow (the sandbox runtime has an `allowPty` option; Claude Code does not expose it):

| Excluded command | Why |
|---|---|
| `Scripts/verify.sh *` | its UIKit adapter step runs `xcodebuild test` on a simulator |
| `Scripts/uitest.sh *` | runs `xcodebuild test` on a simulator |
| `Scripts/test.sh *` | the same xcodebuild steps when it is called with arguments |

The excluded commands still go through the permission rules and the `PreToolUse` guard, but their build phases run with the developer's access, which is why the list is kept to these three wrappers.
This is a remaining risk, not a closed one: a test or build phase the agent changed runs unsandboxed when one of these scripts runs.
What still stands between such a change and the repository is a person reviewing the diff before committing it, and CI running the same scripts on a clean GitHub runner.
For every command the sandbox covers, an allowed `xcodebuild` and the build phase it runs stay inside the sandbox.

## 8. Deterministic scripts

[`Scripts/check-invariants.sh`](../Scripts/check-invariants.sh) checks target imports, domain purity, UI/data isolation, app-target thinness, view-model ownership, flow purity, wire-ID containment, domain numeric types, public `Sendable` declarations, product-flow guarantees, and package dependencies.

It emits `file:line: error: [INV-n] message`, supports a visible `invariant:allow` marker on an exceptional line, and provides `--self-test` to prove that every violation class is detected.

[`Scripts/check-structure.sh`](../Scripts/check-structure.sh) is the fast import-boundary subset of that guard.
It searches with `grep`, fails loudly when the search tool or an expected source directory is missing rather than reporting success, and accepts a `STRUCTURE_ROOT` override so it can be pointed at a temporary tree.

[`Scripts/verify.sh`](../Scripts/verify.sh) runs the hook self-test and the guard self-test, checks the real repository, runs strict SwiftLint and every package test, runs the UIKit adapter tests against a simulator, and builds the app for an iOS simulator.

Device selection for anything that needs a real simulator lives in [`Scripts/simulator.sh`](../Scripts/simulator.sh), which both `Scripts/test.sh --uikit` and `Scripts/uitest.sh` source so one implementation resolves a device to a UDID.

[`Scripts/uitest.sh`](../Scripts/uitest.sh) stays outside that pipeline and drives the real flow on a simulator. It is a release gate rather than a per-change one, because booting a simulator and driving the flow costs about three minutes where the package tests cost milliseconds.

```bash
Scripts/verify.sh
```

This layered setup keeps AI assistance reproducible for anyone who clones the repository while keeping the shipped application independent of AI tooling.
