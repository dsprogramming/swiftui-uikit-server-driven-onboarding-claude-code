<div align="center">

# 🧭 RouteReady

**A server-driven iOS onboarding flow with a completion screen, built as a worked example of AI-assisted development infrastructure, documentation, and testing.**

**[Run it](#-running-it)** ·
**[Architecture](#-architecture)** ·
**[Behavior → test map](docs/TESTING.md#2-behavior-coverage)** ·
**[AI workflow](#-ai-assisted-development-infrastructure)** ·
**[What is missing](#what-is-missing)**

[![CI](https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/actions/workflows/ci.yml/badge.svg)](https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/actions/workflows/ci.yml)
[![Swift](https://img.shields.io/badge/Swift-6-orange?logo=swift&logoColor=white)](https://www.swift.org)
[![iOS](https://img.shields.io/badge/iOS-18%2B-lightgrey?logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![UI](https://img.shields.io/badge/UI-SwiftUI%20%2B%20UIKit%20navigation-1575F9)](#-architecture)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-agent%20config%20in%20git-D97757)](#-ai-assisted-development-infrastructure)
[![Tests](https://img.shields.io/badge/Swift%20Testing-120%20tests-green)](#tests-where-the-risk-is)
[![Invariants](https://img.shields.io/badge/invariants-12%20self--tested-success)](#executable-architecture-rules)
[![Decisions](https://img.shields.io/badge/recorded%20decisions-26-7B5EA7)](docs/PLAN.md#1-decisions)
[![Flow contract](https://img.shields.io/badge/flow%20contract-v2-blue)](docs/CONFIGURATION.md)
[![Dependencies](https://img.shields.io/badge/dependencies-0-brightgreen)](#-application-and-stack)
[![Version](https://img.shields.io/badge/version-0.1.0-blue)](CHANGELOG.md)
[![License](https://img.shields.io/badge/license-MIT-black)](LICENSE)
[![Web port](https://img.shields.io/badge/web%20port-Playwright-2EAD33?logo=playwright&logoColor=white)](https://github.com/dsprogramming/typescript-server-driven-onboarding-playwright)

</div>

<!-- product-map:start, written by product/map.mjs of server-driven-app-contracts -->
> 🌍 **One product on every platform:** **iOS (this repository)** · [Android](https://github.com/dsprogramming/kotlin-compose-server-driven-onboarding-maestro) · [Web](https://github.com/dsprogramming/typescript-server-driven-onboarding-playwright) · [macOS](https://github.com/dsprogramming/macos-cpp-appkit-server-driven-onboarding) 🚧 · Windows, Linux and a server 📋<br/>
> **What they share:** [one contract](https://github.com/dsprogramming/server-driven-app-contracts) · [one Appium suite](https://github.com/dsprogramming/appium-multiplatform-e2e) in Java, Kotlin, Python, TypeScript, Ruby and C# · [the Mobile Team Handbook](https://github.com/dsprogramming/mobile-team-handbook)<br/>
> **[See the whole product →](https://github.com/dsprogramming/server-driven-app-contracts#-the-whole-product)**
<!-- product-map:end -->

| iPhone 17 Pro | iPhone Duo, open |
|:---:|:---:|
| <img src="docs/images/phone-transport.png" width="260" alt="Transport step on an iPhone 17 Pro: the car behind the title, the options below, Car selected"> | <img src="docs/images/duo-open.png" width="560" alt="Equipment step on an open iPhone Duo: the parcel with three items on the left, the list on the right"> |

🎨 **[Design](docs/design/README.md):** the design kit, every screen in light and dark, the adaptive layouts, and [how to bring them to another platform](docs/design/PORTING.md).

<!-- TOC -->
## 📑 Contents

- [⚠️ What this is and what it is not](#-what-this-is-and-what-it-is-not)
- [🤖 AI-assisted development infrastructure](#-ai-assisted-development-infrastructure)
  - [Why this shape](#why-this-shape)
- [✅ Verification that runs](#-verification-that-runs)
  - [Tests where the risk is](#tests-where-the-risk-is)
  - [Executable architecture rules](#executable-architecture-rules)
  - [The release gate](#the-release-gate)
  - [What is missing](#what-is-missing)
- [🧱 Architecture](#-architecture)
  - [Package graph](#package-graph)
  - [Runtime flow](#runtime-flow)
  - [Server-driven flow](#server-driven-flow)
- [📦 Application and stack](#-application-and-stack)
- [🚀 Running it](#-running-it)
- [🗂 Repository structure](#-repository-structure)
- [📚 Documentation](#-documentation)
- [📊 Status](#-status)
  - [Deliberately out of scope](#deliberately-out-of-scope)
- [📄 License](#-license)
<!-- /TOC -->

## ⚠️ What this is and what it is not

**What this is:** a learning repository.
It is a sample, a reference, a piece of example code.
It is not a product, not a library, and not something to ship.
It exists to show four things in one place: how to build development infrastructure for working with an AI agent, how to structure documentation, how to decide where tests belong, and what a `LocalPackages` architecture with a server-driven flow looks like.

The app is versioned: the latest release [`v0.1.0`](CHANGELOG.md) is a git tag, and the same version lives in `MARKETING_VERSION` in the Xcode project.
The flow has a contract of its own, version 2 at tag `v0.1.0`, which lives in the [`server-driven-app-contracts`](https://github.com/dsprogramming/server-driven-app-contracts) repository; [CONFIGURATION.md](docs/CONFIGURATION.md) says how this app uses it.

**What is deliberately absent:** authentication, live networking, persistence, mapping, background location, analytics, and production forecasting.
None of it is missing by accident.
Each omission is recorded with the condition that would bring it back, in [Deferred work](docs/PLAN.md#5-deferred-work) and [Deliberately out of scope](#deliberately-out-of-scope).

**The original client.** This iOS app came first, and its release `v0.0.2` is the specification for its ports.
[RouteReady for the web](https://github.com/dsprogramming/typescript-server-driven-onboarding-playwright) ports it to the browser in TypeScript: the same documented behaviors, copy, configuration files, and test identifiers, with every behavior traced to the Playwright tests that prove it in Chromium, Firefox, WebKit, and a phone viewport.
[RouteReady for Android](https://github.com/dsprogramming/kotlin-compose-server-driven-onboarding-maestro) ports it to Kotlin and Jetpack Compose, with JVM, Compose, and Maestro tests.
One [Appium suite](https://github.com/dsprogramming/appium-multiplatform-e2e), written in Java, Kotlin, Python, TypeScript, Ruby and C#, runs the same 16 user journeys on this app, on Android and on the web; for now it tests release `v0.0.3` of this app.
Each place where a platform genuinely differs is recorded there as a decision, so the three clients stay one product.
Since then this app has moved to version 2 of the flow, and the ports follow it later.

> A small scope is not permission for a low standard. Size and quality are two different axes, and this repository shortens the first one on purpose while holding the second.

## 🤖 AI-assisted development infrastructure

This is the part worth reading first, because it is the part most repositories leave in a chat window.

Everything an agent needs in order to work here is a tracked file.
[AGENTS.md](AGENTS.md) holds the product constraints, the engineering constitution, and the process rules for any agent, Codex and other tools included.
[CLAUDE.md](CLAUDE.md) imports it and adds the Claude Code workspace.
[docs/AI-WORKFLOW.md](docs/AI-WORKFLOW.md) explains how the pieces fit together.

| Layer | Count | What it does |
|---|---|---|
| Project instructions | 2 files | `AGENTS.md` for every agent: the fixed technical frame, twelve constitution rules, eight process rules, task guides; `CLAUDE.md` imports it and adds the Claude Code workspace |
| [Skills](.claude/skills) | 4 | Loaded by task type: `architecture-rules`, `spm-scaffold`, `swift-testing-style`, `ui-testing` |
| [Agents](.claude/agents) | 4 | `architecture-guard` and `decision-auditor` report without editing; `swift-test-writer` and `ui-test-writer` write tests |
| [Commands](.claude/commands) | 8 | `/status`, `/next-block`, `/start-block`, `/check-dod`, `/check-invariants`, `/finish-block`, `/fix-review`, `/release-check` |
| Hooks | 3 | `PreToolUse` refuses forbidden commands anywhere in a chain; `PostToolUse` lints an edited Swift file; `Stop` runs the cross-file invariant guard |
| Hook tests | 1 script | [`Scripts/test-hooks.sh`](Scripts/test-hooks.sh) proves every hook, and runs first in `Scripts/verify.sh` |
| [Permissions](.claude/settings.json) | 1 file | Commits, pushes, destructive Git, privilege escalation, network clients, web fetches and searches, and secret reads are denied |

### Why this shape

**Instructions live in Git, not in a conversation.** A rule stated in a chat is gone when the session ends, and the next session reinvents it.
A rule in `AGENTS.md` is reviewable, diffable, and arrives with the repository.

**One rulebook, whichever agent reads it.** `AGENTS.md` is the convention other coding agents read, and `CLAUDE.md` imports it rather than repeating it, so the two cannot drift.
The enforcement is honest about its reach: hooks and permissions exist only in Claude Code, while `Scripts/verify.sh` fails a bad change no matter which agent made it ([D19](docs/PLAN.md#d19--one-instruction-file-for-every-agent)).

**Skills are split by task rather than concatenated.** The alternative is one instruction file that covers everything; a file long enough to cover everything is a file that gets skimmed.
Four narrow skills load only where they apply, and the process rules say when: before moving a type, before touching `Package.swift`, before writing a package test, before touching the end-to-end suite.

**The review agents do not write.** `architecture-guard` and `decision-auditor` report and stop.
A reviewer that can also apply its own fixes hides what it found, and the finding is the valuable half.
`decision-auditor` has read and search tools only; `architecture-guard` also has Bash, to run the guard scripts, so for it the limit is an instruction rather than a missing tool, and the documentation says so.

**The lint hook runs on `PostToolUse`, not `PreToolUse`.** By then the edit is already on disk, so the linter has a real file to read and autocorrection has something to correct.
A pre-edit hook could only guess at the text that is about to be written.

**The invariant guard runs on `Stop`, not per file.** Import direction, dependency cycles, and a view model that quietly acquires a repository are cross-file properties.
A per-file hook cannot see them, so the expensive check runs once, when the work claims to be finished.

**Permissions deny publication, not inspection.** The agent may read, build, test, and stage.
It may not commit, push, fetch over the network, or read secrets, and it prints a ready-to-paste command instead.
This is decision [D14](docs/PLAN.md#d14--git-control), and it is enforced by [`.claude/settings.json`](.claude/settings.json) rather than by good intentions.

**A permission rule sees the start of a command; the guard sees all of it.** `git status && git commit`, `bash -c 'git push'`, and `git -C . commit` all begin with something allowed.
[`guard-bash.py`](.claude/hooks/guard-bash.py) reads the whole line on `PreToolUse` and refuses the forbidden part wherever it sits.
It is defence in depth for a cooperative agent, as decision [D18](docs/PLAN.md#d18--agent-guardrails-are-programs-with-tests) says, not a sandbox.

**Every hook has a test.** A hook that silently stops blocking is worse than none, because people keep trusting it.
`Scripts/test-hooks.sh` sends each hook the payload Claude Code would send and checks the verdict, and the Bash guard proves 36 refusals and 22 allowed commands in its own `--self-test`.

**Instructions are advisory; scripts are not.** This is why the next section exists: every rule the constitution states is also an executable check, because a rule nobody can run is a rule that drifts.

## ✅ Verification that runs

### Tests where the risk is

**120 tests in 21 suites** are reported by `Scripts/verify.sh`, written with [Swift Testing](https://developer.apple.com/xcode/swift-testing/) — no BDD layer and no empty `Given`/`When`/`Then` wrappers.
The simulator run repeats the three-test navigation-seam suite, so the distinct set is 117 tests across 20 suites.

The packages also declare macOS, so **109 of the 117 distinct tests run on the host** through `swift test` in milliseconds and need no simulator: the domain, the reader of the flow, the coordinator, the navigation seam, and the design tokens.

The remaining **eight are UIKit adapter tests** that run on a simulator through `Scripts/test.sh --uikit`, because `UIKitNavigationRouter` and its navigation observer exist only where UIKit does and compile away on the host.
Testing the seam with a fake proves the protocol; it cannot prove that the adapter installs its delegate, holds it against a weak reference, or reports the index of the screen now on top.

Above the unit tests sit **25 end-to-end scenarios** in [RouteReadyUITests](RouteReadyUITests), the one place where XCTest is still required, because Swift Testing does not cover UI automation.
They address elements by accessibility identity rather than by screen copy, so wording changes cannot break them, and they are written in a step vocabulary so a scenario states what a courier does rather than which element is tapped.
Two of them run XCUITest's accessibility audit, on every screen of the flow and on the request to update; the only ignored issue is contrast on disabled controls, which WCAG 1.4.3 exempts.

They assert results rather than presence: an estimate is checked as a number, with its arithmetic beside it, and every disabled action is followed by the input that enables it.
Seven of them launch the app with a JSON flow of their own, through a debug-only override ([D17](docs/PLAN.md#d17--configuration-override-for-automation)), to prove on screen that a server can add a question, reorder the steps, and set the limits, and what the app does with a flow it cannot use.
Four more decide what a server answers to a plan, so a failure, a rejected answer, an outdated flow, and a hanging connection are proved before there is a server.

Coverage percentage is not a target and is not measured.
Instead, [TESTING.md](docs/TESTING.md#2-behavior-coverage) gives every product behavior an ID, B1 to B29, and names the tests that prove it, so a gap shows up as an empty cell.

### Executable architecture rules

[`Scripts/check-invariants.sh`](Scripts/check-invariants.sh) turns **12 invariants** into executable rules: import direction, a platform-free domain, view models that never own navigation or a repository, the format of the flow that stays inside the data layer, `Decimal` for fractional quantities, no question of a particular flow in the code, and screens that take their style only from the design system.

It ships with `--self-test`, which builds a deliberately broken tree and asserts that **every one of the twelve rules actually fires**, then that a clean tree produces no findings.
A guard nobody has tested is a green light that means nothing.

An exception has to be visible: a suppression requires an `invariant:allow` marker on the exact line and a documented reason.

### The release gate

[`Scripts/verify.sh`](Scripts/verify.sh) is the gate before any work is called done.
It runs the hook self-test and the guard self-test, checks the real repository, runs strict SwiftLint, runs every package test, runs the UIKit adapter tests against a simulator, and builds the app for an iOS simulator.
Its last step sums the `Test run with N tests in M suites` lines from the test runs and fails when the total differs from the counts stated in this README.

[`Scripts/uitest.sh`](Scripts/uitest.sh) stays outside that chain and takes about four minutes, because booting a simulator and driving the flow twenty-five times costs that where the package tests cost milliseconds.
Both scripts resolve a device through [`Scripts/simulator.sh`](Scripts/simulator.sh), which returns a UDID: a bare device name leaves the runtime to `xcodebuild`, which picks the newest installed iOS and then finds nothing when the named iPhone exists only on an older one.

### In continuous integration

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs both scripts on a GitHub-hosted macOS runner, on every push to `main` and every pull request: `Scripts/verify.sh` first, then `Scripts/uitest.sh`, whose result bundle is kept as the `ui-test-results` artifact for two weeks.
A failed or hung scenario is retried once there, and the result bundle records the retry, so a flake is visible rather than hidden.

Anyone with write access can run it by hand: **Actions → CI → Run workflow**, optionally choosing another macOS runner image and naming a simulator.
Hosted macOS capacity is sometimes short, and a job that waits too long is cancelled before it starts; another image has its own queue.
Pushing a version tag runs the same gates and, only if both pass, publishes a GitHub release whose notes are that version's section of [CHANGELOG.md](CHANGELOG.md), as decision [D20](docs/PLAN.md#d20--continuous-integration-and-releases) records.
The [DELIVERY.md](docs/DELIVERY.md) runbook covers the CI triggers, choosing another runner, the release steps, and opening a failed UI test's result bundle.

### What is missing

A README that puts its strengths first invites the check, so here is what a reviewer would find anyway.

| Gap | Consequence | Discharge |
|---|---|---|
| No Ukrainian localization | The app and its flow are English-only, so a Ukrainian-language service would need translated copy first | [D21](docs/PLAN.md#d21--ukrainian-localization-stays-deferred) keeps [TD3](docs/PLAN.md#5-deferred-work) deferred until the first government or Ukrainian customer |
| No test plans (`.xctestplan`) | No locale, appearance, or Dynamic Type configurations; the retry exists only in CI, as an `xcodebuild` flag | Add a plan alongside [TD3](docs/PLAN.md#5-deferred-work), where a second locale makes configurations necessary |
| Coverage is never measured | No percentage in this README is omitted by modesty; there is simply no number to quote | Wire `--enable-code-coverage` into `Scripts/test.sh` if a number is ever required |
| No visual regression tests | Tests pin every token, asset name, and contrast pair of `DesignSystem`, but not how a component looks | Snapshot testing would add a third-party dependency that [D13](docs/PLAN.md#d13--dependencies) excludes; revisit if that decision changes |
| No deep links, backgrounding, or folding scenarios | The 25 scenarios cover every step's rule, completion, every answer to a sent plan, and the flows a server can send, and turning a tablet, but not the app's life outside the flow; XCTest cannot fold an iPhone Duo | Extend once the app has behavior there worth asserting |
| A simulator install flake was observed | One full run had a scenario fail to install the app and pass on rerun; locally nothing retries, and CI retries once | A test plan with a retry policy, as above |
| `RootCoordinator` has no unit test | The window-and-navigation-controller glue is covered only by the app build and the end-to-end suite | Cover it when it carries logic worth asserting; today it wires three objects together |
| Citations in [REVIEW-TODO.md](docs/REVIEW-TODO.md) are not pinned to a commit | The document states that a line number is the line as it stood at the review, but a reader still cannot jump to the code as it was | Pin each citation to the reviewed commit, which needs an absolute GitHub URL and therefore a decision about hardcoding the remote |

## 🧱 Architecture

### Package graph

Four local SwiftPM packages hold **six production targets**, so ownership and import direction are visible to the compiler rather than described in prose.

```
  RouteReady                     app target: lifecycle only, 2 Swift files
      │
      │ imports AppComposition and UIKit, nothing else
      ▼
  AppComposition                 the only place that knows every concrete type
      │
      ├──▶ CourierUI ────┬──▶ AppNavigation     the router and coordinator seams
      │                  ├──▶ DesignSystem      tokens, artwork, components
      │                  └──▶ CourierDomain
      │
      ├──▶ CourierData ─────▶ CourierDomain
      │
      ├──▶ AppNavigation
      │
      └──▶ CourierDomain         no UI framework, no networking, no project target
```

The direction is `CourierUI -> CourierDomain <- CourierData`, and `CourierUI` never imports `CourierData` or `AppComposition`.
The full rule set is the [engineering constitution](docs/ARCHITECTURE.md), and all twelve rules are machine-checked.

### Runtime flow

SwiftUI owns screen layout; UIKit owns navigation through `UINavigationController` and hosted SwiftUI screens.
Screens never push or pop themselves: they report an outcome or a navigation request through a closure, and `OnboardingCoordinator` decides what happens, holding the whole stack vocabulary of `setStack`, `push`, and `pop(to:)`.

The coordinator guards every asynchronous load and every screen callback with a local identity, so a cancelled load or a callback from a screen the courier already left cannot replace the current state.
A requested pop and a system Back converge on one path, because the coordinator rewinds the progress through the flow from the visible stack index that UIKit reports rather than from the fact that a pop was requested.

### Server-driven flow

One JSON document describes the whole flow: the questions, the texts, the options, the order, the conditions, and the estimate.
The app knows five types of steps and never a particular question, so a new question, or one asked only after certain answers, needs no new version of the app.
This step asks about parking only when the courier rides a scooter or drives a car, and works in the city center:

```json
{
  "id": "parking",
  "type": "single_choice",
  "required": true,
  "title": "Where will you park?",
  "when": [
    { "step": "transport", "isOneOf": ["scooter", "car"] },
    { "step": "area", "isOneOf": ["city_center"] }
  ],
  "params": {
    "label": "Parking",
    "options": [
      { "id": "street", "title": "On the street" },
      { "id": "garage", "title": "In a garage" }
    ]
  }
}
```

A flow the app cannot read is replaced by the built-in one as a whole, so the app never runs on half a flow.
A required step from a newer contract is not skipped silently: the app asks the courier to update it.
There is no server yet, so the flow is a file in the app; the contract and its examples live in `server-driven-app-contracts`, and every example is a test here.
The answers go back once, from the summary, as one document; until there is a server the app builds and checks it and sends it nowhere ([D26](docs/PLAN.md#d26--sending-a-plan)).
Details live in [CONFIGURATION.md](docs/CONFIGURATION.md) and the reasoning in [D5](docs/PLAN.md#d5--server-driven-flow) through [D9](docs/PLAN.md#d9--estimate) and [D25](docs/PLAN.md#d25--the-server-describes-the-flow-and-the-answers-go-back-once).

## 📦 Application and stack

A courier answers four questions — transport, required equipment, service area, and weekly availability — and receives an estimate in whole weekly stops.
The result is a planning figure, not a promise of orders or earnings.
The questions are not in the code: they are the built-in flow, and another flow asks others.
Sending the plan leads to a completion screen that restates the estimate, and Plan another week starts again with empty answers; nothing is stored between plans.

| Item | Choice |
|---|---|
| Language | Swift 6 |
| Minimum platform | iOS 18, with macOS 15 declared so platform-independent targets run on the host |
| Screen layout | SwiftUI |
| Navigation | UIKit, `UINavigationController` with hosted SwiftUI screens |
| Composition | Manual dependency injection; no service locator, no DI framework |
| Packages | 4 local SwiftPM packages, 6 production targets, 109 production Swift files |
| Quantities | `Decimal` for domain quantities and coefficients, rounded down once at the end |
| Unit tests | Swift Testing |
| UI automation | XCTest, in `RouteReadyUITests` only |
| Style | SwiftLint, strict |
| Third-party dependencies | None, at runtime or in the package graph |

## 🚀 Running it

You need a Mac with Xcode 16 or later and an iPhone simulator with iOS 18 or later; there are no packages to install.

```bash
git clone https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code.git
```

```bash
open swiftui-uikit-server-driven-onboarding-claude-code/RouteReady.xcodeproj
```

Choose the `RouteReady` scheme and a simulator, then press Run.
The scripts below run from the repository root, and each block is one command.

Run every package test on the host, in milliseconds:

```bash
Scripts/test.sh
```

Add the UIKit adapter tests on a simulator:

```bash
Scripts/test.sh --uikit
```

Check the architecture and product invariants:

```bash
Scripts/check-invariants.sh
```

Prove that the guard detects every violation class:

```bash
Scripts/check-invariants.sh --self-test
```

Lint strictly, or add `--fix` to autocorrect:

```bash
Scripts/lint.sh
```

Run the whole gate — hook and guard self-tests, invariants, lint, package tests, adapter tests, iOS build:

```bash
Scripts/verify.sh
```

Prove every Claude Code hook blocks and passes what it should:

```bash
Scripts/test-hooks.sh
```

Drive the flow end to end on a simulator, about four minutes:

```bash
Scripts/uitest.sh
```

Pick the simulator yourself, by name or by UDID:

```bash
UITEST_DEVICE='iPhone 17 Pro' Scripts/uitest.sh
```

Pack the debug app for any simulator, the file a release carries:

```bash
Scripts/simulator-app.sh
```

SwiftLint is needed only by `Scripts/lint.sh` and `Scripts/verify.sh`; the app builds without it.

On GitHub, the same gates run in [Actions](https://github.com/dsprogramming/swiftui-uikit-server-driven-onboarding-claude-code/actions/workflows/ci.yml); **Run workflow** starts them by hand.

## 🗂 Repository structure

```
RouteReady/
├── AGENTS.md               rules for any coding agent: constraints, constitution, process rules, task guides
├── CLAUDE.md               imports AGENTS.md and adds the Claude Code workspace
├── README.md               this file
├── LICENSE                 MIT
├── CHANGELOG.md            what each tagged version contains
├── RouteReady/             app target: lifecycle only, 2 Swift files
├── RouteReady.xcodeproj    the shared RouteReady scheme lives here
├── RouteReadyUITests/      25 end-to-end scenarios, split into Base, Pages, Steps, Tests, Fixtures
├── LocalPackages/
│   ├── AppToolkit/         AppNavigation
│   ├── DesignSystem/       tokens, artwork, and components
│   ├── CourierOnboarding/  CourierDomain, CourierData, CourierUI
│   └── AppComposition/     the only concrete assembly point
├── Scripts/                lint, test, test-hooks, check-structure, check-invariants, verify, uitest, simulator, simulator-app, design-kit
├── docs/                   13 documents, indexed in docs/README.md
├── .github/workflows/      CI: verify, end-to-end tests, and releases from version tags
└── .claude/                8 commands, 4 agents, 4 skills, 3 hooks, permissions
```

## 📚 Documentation

The README is a pointer.
Every claim above is proved by one of these.

- **[docs/README.md](docs/README.md)** — the index: where to start, and what each document answers
- **[PLAN.md](docs/PLAN.md)** — [decisions D1–D25](docs/PLAN.md#1-decisions) · [configuration contract](docs/PLAN.md#2-configuration-contract) · [test strategy](docs/PLAN.md#3-test-strategy) · [work blocks](docs/PLAN.md#4-work-blocks) · [deferred work](docs/PLAN.md#5-deferred-work) · [product assumptions](docs/PLAN.md#6-product-assumptions)
- **[ARCHITECTURE.md](docs/ARCHITECTURE.md)** — package boundaries, runtime flow, and the engineering constitution
- **[CONFIGURATION.md](docs/CONFIGURATION.md)** — where the flow comes from, and what the app does with one it cannot use
- **[Design](docs/design/README.md)** — the design section: [design system](docs/design/DESIGN-SYSTEM.md) · [every screen](docs/design/SCREENS.md) · [adaptive layout](docs/design/ADAPTIVE-LAYOUT.md) · [porting](docs/design/PORTING.md) · the design kit and the original pictures
- **[TYPE-GRAPH.md](docs/TYPE-GRAPH.md)** — type ownership by target, and the abstractions left out on purpose
- **[TESTING.md](docs/TESTING.md)** — test layers, every product behavior mapped to the tests that prove it, fixtures, and how to run each suite
- **[DEFINITION-OF-DONE.md](docs/DEFINITION-OF-DONE.md)** — global criteria and a checklist per work block
- **[AI-WORKFLOW.md](docs/AI-WORKFLOW.md)** — how instructions, skills, agents, commands, hooks, permissions, and scripts fit together
- **[DELIVERY.md](docs/DELIVERY.md)** — CI, choosing a runner, releases, and what to do when CI fails
- **[REVIEW-TODO.md](docs/REVIEW-TODO.md)** — the review backlog, with acceptance criteria per finding

## 📊 Status

| Area | State |
|---|---|
| [Work blocks](docs/PLAN.md#4-work-blocks) | 8 of 8 implemented |
| [Review backlog](docs/REVIEW-TODO.md) | 25 of 25 findings closed |
| Tests | 120 tests in 21 suites, plus 25 end-to-end scenarios; all passing |
| Hooks | 3, each proved by `Scripts/test-hooks.sh` |
| Invariants | 12, each proved detectable by `--self-test` |
| [Deferred work](docs/PLAN.md#5-deferred-work) | 7 items open, each with a recorded revisit trigger |
| [Product assumptions](docs/PLAN.md#6-product-assumptions) | 5 recorded |
| Release | [v0.1.0](CHANGELOG.md); v0.0.2 stays the specification for [the web port](https://github.com/dsprogramming/typescript-server-driven-onboarding-playwright) and [the Android port](https://github.com/dsprogramming/kotlin-compose-server-driven-onboarding-maestro) |
| Known gaps | Listed in [What is missing](#what-is-missing), not hidden |

### Deliberately out of scope

Authentication, live networking, caching, persistence, mapping, background location, analytics, localization, and production forecasting.
Each has a revisit trigger in [Deferred work](docs/PLAN.md#5-deferred-work); none is waiting on effort alone.
Ukrainian localization has its own recorded decision, [D21](docs/PLAN.md#d21--ukrainian-localization-stays-deferred).

## 📄 License

[MIT](LICENSE).
