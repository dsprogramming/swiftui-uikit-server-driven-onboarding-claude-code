# AGENTS.md — RouteReady

These are the rules for any coding agent working in this repository, whichever tool runs it.
Claude Code reads them through [CLAUDE.md](CLAUDE.md), which imports this file and adds only what is specific to Claude Code.

RouteReady is a server-driven iOS onboarding flow for independent couriers, followed by a completion screen.
The built-in flow has six steps and creates an operating estimate from transport, required equipment, service area, and weekly availability.

## Language policy

All code, comments, identifiers, documentation, and commit messages are written in English.

## Data

Everything the agent reads goes to the model provider, so the data boundary is what the agent may read.

- Forbidden: secrets, keys, tokens, personal data of citizens, production data, database dumps and logs with personal data.
- Test data is synthetic and lives in the repository.
- A project with sensitive data uses only a plan or contract that does not store the data and does not train on it, and records that decision in [`docs/PLAN.md`](docs/PLAN.md).
- Reading files with secrets is blocked in `permissions.deny` (`.env`, `*.pem`, `*.key`, `*.p8`, `*.p12`, `~/.ssh`, `~/.aws`), not only forbidden in the text.
- If you find a secret, stop, tell the person, and treat the secret as compromised and rotated.

## Sandbox

Bash runs in a sandbox; the expected Codex mode is `sandbox_mode = "workspace-write"` with the network disabled.
The shared Claude Code policy is the `sandbox` block in `.claude/settings.json`.

## Document map

| Document | Purpose |
|---|---|
| [README.md](README.md) | Entry point: what the repository proves, the AI infrastructure, verification, architecture, and run commands |
| [CHANGELOG.md](CHANGELOG.md) | What each tagged version contains |
| [docs/README.md](docs/README.md) | Documentation index: which document answers which question |
| [docs/PLAN.md](docs/PLAN.md) | Recorded technical decisions, work blocks, deferred work, and product assumptions |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Package boundaries, runtime flow, and the engineering constitution |
| [docs/CONFIGURATION.md](docs/CONFIGURATION.md) | Flow and product configuration contracts |
| [docs/design/README.md](docs/design/README.md) | Design section: the original pictures and what a port of the app has to match |
| [docs/design/DESIGN-SYSTEM.md](docs/design/DESIGN-SYSTEM.md) | Design tokens, components, and artwork rules |
| [docs/design/ADAPTIVE-LAYOUT.md](docs/design/ADAPTIVE-LAYOUT.md) | How a screen adapts to a phone, a folding phone, a tablet, and a desktop window |
| [docs/TYPE-GRAPH.md](docs/TYPE-GRAPH.md) | Type ownership by target and deliberately excluded abstractions |
| [docs/TESTING.md](docs/TESTING.md) | Test layers, every product behavior mapped to the tests that prove it, fixtures, and how to run each suite |
| [docs/DEFINITION-OF-DONE.md](docs/DEFINITION-OF-DONE.md) | Global and per-block acceptance criteria |
| [docs/REVIEW-TODO.md](docs/REVIEW-TODO.md) | Review findings with acceptance criteria |
| [docs/AI-WORKFLOW.md](docs/AI-WORKFLOW.md) | How instructions, guides, hooks, permissions, and scripts fit together |
| [docs/DELIVERY.md](docs/DELIVERY.md) | CI triggers, runner choice, releases, and the UI test result bundle |

## Product constraints

- SwiftUI owns screen layout; UIKit owns navigation through `UINavigationController` and hosted SwiftUI screens.
- The flow is one JSON document with the questions, the texts, the order, and the conditions; its contract belongs to the `server-driven-app-contracts` repository.
- The app knows five types of steps and never a particular question: no step ID or option ID of a flow appears in its code.
- A flow has one summary, it is last and has no condition, and a step refers only to steps in front of it.
- An answer belongs to its step and is never cleared; only answers of steps on the path are shown and used.
- The answers are sent once, from the summary, which stays until there is an answer; a retry of the same plan repeats its ID, and a changed answer makes a new one.
- An accepted plan replaces the whole stack with a completion screen; Back cannot reopen committed answers, and planning another week starts with none.
- Start over on the summary revisits the plan from the top with every answer kept; it is a review, not a reset.
- A flow the app cannot read is replaced by the built-in one as a whole; a required step the app does not know asks the courier to update the app instead.
- The result is a planning estimate in weekly stops, not a financial promise or dispatch commitment.
- Until there is a server, a plan is built and checked on the device and sent nowhere, and the completion screen says so.
- There is no authentication, live networking, persistence, mapping, background location, or production forecasting in the current scope.

## Fixed technical frame

- Swift 6, iOS 18+ on iPhone and iPad, and macOS 15 host-test declarations.
- The layout follows the size class and the window, never the device model or the orientation.
- Four local SwiftPM packages and six production targets.
- Dependency direction: `CourierUI -> CourierDomain <- CourierData`.
- `CourierUI` may also use `AppNavigation` and `DesignSystem`; `AppComposition` is the only concrete assembly point.
- The app target imports `AppComposition` and UIKit only.
- Manual dependency injection; no service locator or DI framework.
- Everything that knows the format of a flow lives in `CourierData`.
- Quantities and coefficients use `Decimal` until the final whole result.
- Swift Testing for package tests, XCTest only in `RouteReadyUITests`, and SwiftLint for static style checks.
- No third-party runtime or package dependencies.

## Canonical commands

Use repository scripts rather than hand-written build commands.
They need macOS with Xcode; `Scripts/lint.sh` and `Scripts/verify.sh` also need SwiftLint, and the simulator commands need an installed iOS simulator.

| Command | Purpose |
|---|---|
| `Scripts/lint.sh` | Strict SwiftLint; add `--fix` for autocorrection |
| `Scripts/test.sh` | Test all packages on the host |
| `Scripts/test.sh CourierOnboarding` | Test one package |
| `Scripts/test.sh --app` | Test all packages and build the iOS app |
| `Scripts/test.sh --uikit` | Test all packages and run the UIKit adapter tests on a simulator |
| `Scripts/check-structure.sh` | Fast import-boundary check |
| `Scripts/check-invariants.sh` | Architecture and product-contract guard |
| `Scripts/check-invariants.sh --self-test` | Prove that the guard detects each violation class |
| `Scripts/test-hooks.sh` | Prove every Claude Code hook in `.claude/hooks/` blocks and passes what it should |
| `Scripts/verify.sh` | Hook self-test, guard self-test, invariants, lint, package tests, UIKit adapter tests, and iOS build |
| `Scripts/uitest.sh` | End-to-end suite on a simulator; a release gate, and required after changing a screen, an identifier, the coordinator, or a fixture |
| `Scripts/update-specification.sh` | Copy the built-in flow of a `server-driven-app-contracts` checkout into the app, and its examples into the package tests; the copies are not edited by hand |

`.github/workflows/ci.yml` runs `Scripts/verify.sh` and then `Scripts/uitest.sh` on GitHub for every push to `main` and every pull request, and publishes a release for a version tag only after both pass.

## Handbook scripts

- The scripts in `Scripts/handbook` come from the Mobile Team Handbook: do not edit them here, take a newer version with `python3 Scripts/handbook/handbook.py update`.
- Before a new branch run `python3 Scripts/handbook/git/chain.py`: the branch starts from the tip, and its PR targets the tip.
- Inside a chain write `Related: #N`, not `Closes #N`; the chain is merged from the bottom with merge commits.
- `python3 Scripts/handbook/git/chain.py --merge` merges the chain and asks a person before every change; an agent runs it only when the person asks for the merge.
- `python3 Scripts/handbook/ci/runs.py` shows what CI is doing, `--watch` waits for it after a push, and `--report` explains a failure.

## Engineering constitution

1. Dependencies follow the target graph and do not cycle.
2. `CourierDomain` contains no UI framework, Observation, networking implementation, or project-target dependency.
3. `CourierUI` never imports `CourierData` or `AppComposition`.
4. The app target contains lifecycle code only and does not import feature modules directly.
5. View models do not own navigation, a coordinator, a flow, its progress, or a repository.
6. Flow progression is synchronous and platform-independent.
7. The format of a flow remains inside `CourierData` and its resources.
8. Quantities use `Decimal` where a fraction is possible.
9. Public domain values declare `Sendable` explicitly wherever possible.
10. The app never names a step or an option of a particular flow, so a new question needs no new app.
11. No third-party package dependencies are introduced silently.
12. Screens take every colour, font, size, icon, and illustration from `DesignSystem`; a missing one is added there first.

`Scripts/check-invariants.sh` checks these rules as INV-1 to INV-12, so a violation fails verification whichever agent wrote it.

## Task guides

The guides live under `.claude/` because Claude Code loads them automatically, but they are plain Markdown and bind every agent.
Read the matching guide before starting the task.

| Before you | Read |
|---|---|
| Create, move, or change the imports or ownership of a Swift type | [`.claude/skills/architecture-rules/SKILL.md`](.claude/skills/architecture-rules/SKILL.md) |
| Edit a `Package.swift`, a target, a resource, or the Xcode project | [`.claude/skills/spm-scaffold/SKILL.md`](.claude/skills/spm-scaffold/SKILL.md) |
| Write or change a package test | [`.claude/skills/swift-testing-style/SKILL.md`](.claude/skills/swift-testing-style/SKILL.md) |
| Write or change anything in `RouteReadyUITests`, an accessibility identifier, or a configuration fixture | [`.claude/skills/ui-testing/SKILL.md`](.claude/skills/ui-testing/SKILL.md) |
| Review a change for boundary or decision violations | [`.claude/agents/architecture-guard.md`](.claude/agents/architecture-guard.md) and [`.claude/agents/decision-auditor.md`](.claude/agents/decision-auditor.md) |
| Prepare a release | [`.claude/commands/release-check.md`](.claude/commands/release-check.md) |

## Process rules

1. Read the relevant recorded decisions in `docs/PLAN.md` before making a non-trivial implementation choice.
2. Read the matching task guide above before changing Swift types, tests, or package structure.
3. Keep architecture, configuration, type-ownership, testing, and workflow documentation synchronized with code; a changed behavior updates its row in `docs/TESTING.md`.
4. Run the narrowest relevant tests while editing and `Scripts/verify.sh` before declaring work complete.
5. Never suppress an invariant without placing `invariant:allow` on the exact line and documenting the reason in review.
6. Never run `git commit` or `git push`. Show the user a ready-to-paste command instead.
7. Commit messages contain no AI attribution or co-author footer.
8. Do not fetch from the network or read credentials; the project builds and tests offline.

## What is enforced, and where

The scripts are the same for every agent: a change that breaks a boundary, an invariant, lint, or a test fails `Scripts/verify.sh` no matter who made it.

The hooks and permissions in `.claude/settings.json` run only inside Claude Code.
There they refuse commits, pushes, network clients, and secret reads, lint each edited Swift file, and run the invariant guard before a task ends.
There Bash also runs in the sandbox, and the permissions are the second line.
The exception is `Scripts/verify.sh`, `Scripts/uitest.sh`, and `Scripts/test.sh`: their `xcodebuild test` step needs a pseudo-terminal the sandbox does not allow, so they run outside it, together with any test or build phase they execute ([why](docs/AI-WORKFLOW.md)).
Under any other agent those protections are absent, so process rules 4, 6, and 8 rest on the agent and on the sandbox its tool provides.
Run `Scripts/verify.sh` yourself before reporting work as done, rather than assuming a hook did.

## Reviewing this repository

A reviewer's agent can check the repository's claims without changing anything:

1. Run `Scripts/verify.sh`, then `Scripts/uitest.sh`.
2. Compare the counts and statuses in `README.md` and `docs/TESTING.md` with what those runs printed.
3. Pick behaviors from the table in `docs/TESTING.md` and confirm that the named tests assert them.
4. Check `docs/REVIEW-TODO.md` findings against the code, and the decisions in `docs/PLAN.md` against the package graph.
