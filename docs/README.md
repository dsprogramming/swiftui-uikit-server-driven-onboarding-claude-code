# Documentation index

Fifteen documents, including this one. Each answers a different question, and none repeats another.

Start with whichever question you actually have.

## Where to start

| If you want to know | Read |
|---|---|
| Why a choice was made the way it was | [PLAN.md](PLAN.md#1-decisions) |
| What a package may import, and what the domain may not touch | [ARCHITECTURE.md](ARCHITECTURE.md) |
| Where the flow comes from and what the app does with one it cannot use | [CONFIGURATION.md](CONFIGURATION.md) |
| Which target owns a type, and what was left out on purpose | [TYPE-GRAPH.md](TYPE-GRAPH.md) |
| How the app looks, how it adapts to a tablet or a folding phone, and what a port has to match | [design/](design/README.md) |
| How to bring the design to Android or the web | [design/PORTING.md](design/PORTING.md) |
| Which test proves a behavior, and how to run each suite | [TESTING.md](TESTING.md) |
| What has to be true before work is called done | [DEFINITION-OF-DONE.md](DEFINITION-OF-DONE.md) |
| How the agent configuration in `.claude/` fits together | [AI-WORKFLOW.md](AI-WORKFLOW.md) |
| How CI runs, how to choose a runner, and how a release is published | [DELIVERY.md](DELIVERY.md) |
| What a review found, and whether it was closed | [REVIEW-TODO.md](REVIEW-TODO.md) |

The product overview, the stack, and the commands live in the [repository README](../README.md). The rules an agent has to follow live in [AGENTS.md](../AGENTS.md), which [CLAUDE.md](../CLAUDE.md) imports for Claude Code.

## The documents

### [PLAN.md](PLAN.md)

The record of what was decided and why, so a later change cannot silently replace an earlier trade-off.

- [1. Decisions](PLAN.md#1-decisions) — D1 to D25, from platform and package ownership to the server-driven flow, the completion screen, flow fixtures, agent guardrails, one instruction file for every agent, continuous integration, the localization trigger, the design system, and adaptive layouts
- [2. Configuration contract](PLAN.md#2-configuration-contract) — what a production source would have to expose
- [3. Test strategy](PLAN.md#3-test-strategy) — each risk paired with the verification that covers it
- [4. Work blocks](PLAN.md#4-work-blocks) — the eight blocks and their state
- [5. Deferred work](PLAN.md#5-deferred-work) — seven open items, each with the trigger that would revive it
- [6. Product assumptions](PLAN.md#6-product-assumptions) — the five working assumptions behind the estimate

### [ARCHITECTURE.md](ARCHITECTURE.md)

Package boundaries, the runtime flow through the coordinator, and the engineering constitution whose twelve rules are machine-checked by `Scripts/check-invariants.sh`.

### [CONFIGURATION.md](CONFIGURATION.md)

Where the flow comes from, what a change of it can do without a new app, and what a courier sees when the app cannot use it; the contract itself is in `server-driven-app-contracts`.

### [TYPE-GRAPH.md](TYPE-GRAPH.md)

Type ownership target by target, and the abstractions that were considered and deliberately not introduced.

## Design

### [design/README.md](design/README.md)

The entry to the design section: the design kit, the flow, the pictures the design came with, what a port matches, and which platform uses which arrangement.

### [design/DESIGN-SYSTEM.md](design/DESIGN-SYSTEM.md)

The tokens, components, and artwork rules of design 5.0, where each lives in code, and where the app deliberately differs from the pictures.

### [design/SCREENS.md](design/SCREENS.md)

Every screen with its components and its picture, in light and dark and in each arrangement.

### [design/PORTING.md](design/PORTING.md)

The order of work for a port, the Android name of each part, and a checklist.

### [design/ADAPTIVE-LAYOUT.md](design/ADAPTIVE-LAYOUT.md)

The four arrangements of a screen, the rule that chooses one, their sizes, and what a folding phone and a tablet add.

## Quality and process

### [TESTING.md](TESTING.md)

The test layers, a table that maps every product behavior B1 to B23 to the package tests and end-to-end scenarios that prove it, the flow fixtures, the hook tests, and the commands that run each suite.
It is the table a port of the app to another platform extends with its own column.

### [DEFINITION-OF-DONE.md](DEFINITION-OF-DONE.md)

The global criteria that apply to every change, followed by a checklist for each work block.

### [AI-WORKFLOW.md](AI-WORKFLOW.md)

How project instructions, skills, agents, commands, hooks, permissions, and verification scripts relate, and why each hook is attached to the event it is attached to.

### [DELIVERY.md](DELIVERY.md)

The runbook for the CI triggers, choosing another macOS runner when the default one waits, publishing a release from the changelog and the version in the Xcode project, and downloading the `ui-test-results` bundle to open a failed `.xcresult`.

### [REVIEW-TODO.md](REVIEW-TODO.md)

The backlog from the full project review, with a severity and acceptance criteria per finding, and the resolution recorded under each one. It exists so review findings survive the conversation that produced them.
