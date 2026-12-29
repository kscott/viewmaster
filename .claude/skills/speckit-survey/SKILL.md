---
name: "speckit-survey"
description: "Pre-plan codebase survey. Run after /speckit-specify (and /speckit-clarify), before /speckit-plan. Explores the whole codebase to surface existing patterns, seams and abstractions the planner should know about before designing the feature."
argument-hint: "Optional area to orient toward"
compatibility: "Requires spec-kit project structure with .specify/ directory"
metadata:
  author: "kscott"
  source: "ported from get-clear .claude/commands/speckit.survey.md"
user-invocable: true
---

## User Input

```text
$ARGUMENTS
```

Consider the user input before proceeding (if not empty).

## Targets

The agents' prompts refer to this section. When a target is added, renamed or removed, update
it here (and in `.claude/skills/critique/SKILL.md`), in the same commit as the change.

- `ViewmasterCore` (`Sources/ViewmasterCore/`): every decision, no AppKit or SwiftUI
- `ViewmasterApp` (`Sources/ViewmasterApp/`): SwiftUI/AppKit views; draws what Core decides
- `ViewmasterRelease` (`Sources/ViewmasterRelease/`): `viewmaster-release`, `scripts/release`'s way into Core's release decisions; parses arguments, decides nothing
- `ViewmasterCoreTests` (`Tests/ViewmasterCoreTests/`): Swift Testing, one `*Spec.swift` per Core file
- `ViewmasterAppTests` (`Tests/ViewmasterAppTests/`): Swift Testing on the app's own windows, through `TestWindow`
- `ViewmasterReleaseTests` (`Tests/ViewmasterReleaseTests/`): Swift Testing on the release tool

Docs every agent reads first: `docs/spec.md` (the product), `ARCHITECTURE.md` (structure and
decision log), `CLAUDE.md` (engineering and testing rules).

## Outline

1. Run `python3 .specify/scripts/python/check_prerequisites.py --json --paths-only` from the
   repo root and parse FEATURE_SPEC, FEATURE_DIR and BRANCH. It's read-only; it doesn't create
   plan files. If FEATURE_SPEC doesn't exist, stop: run `/speckit-specify` first.

2. Read FEATURE_SPEC to understand the general problem area. Don't treat it as a search query.
   The spec says where to orient; the agents explore from there.

3. Launch two agents in parallel, filling in `$FEATURE_SPEC`, the Targets section and the docs
   list in each prompt.

---

### Agent 1 — Existing capability landscape

Prompt:

```
You are preparing a technical planner to design a new feature for Viewmaster, a native Mac
viewer for a folder of Markdown files (Swift package, SwiftUI, Apex for rendering).

Before surveying any code, read: docs/spec.md, ARCHITECTURE.md, CLAUDE.md.

Targets: <paste the Targets section>

Read the feature spec at $FEATURE_SPEC to understand the general problem area.

Then explore the whole codebase broadly. Your goal is NOT to find things that implement this
feature; it doesn't exist yet. Your goal is a landscape of what already exists that a
designer needs to know before committing to an approach.

Look for:
- Types, protocols and functions that already exist in this problem space
- Patterns the new feature should follow or extend (how Core types are shaped, how the app
  consumes them, how tests are structured)
- Requirements in docs/spec.md beyond this feature's own that constrain it (e.g. "never writes
  to the folder", "rendering matches Marked")
- Conventions in naming, file structure and the Core/App split the feature must conform to
- Concepts that don't have a name yet but probably should: places where a new type or protocol
  would make the feature cleaner and also improve what already exists

The most useful thing you can surface is not just what exists, but what wants to exist: an
abstraction this feature needs that would also clean up something already there.

Don't evaluate risk or attachment points; that's Agent 2's job. Report what exists, what
conventions apply, and what new abstractions the design should consider.
```

---

### Agent 2 — Seams and risk survey

Prompt:

```
You are helping a technical planner understand where a new feature would land in Viewmaster
and what it would disturb.

Before surveying any code, read: docs/spec.md, ARCHITECTURE.md, CLAUDE.md.

Targets: <paste the Targets section>

Read the feature spec at $FEATURE_SPEC to understand the general area.

Then survey the whole codebase for:
- Seams: the specific places new code would attach, and what shape it must be to fit cleanly
- Decisions that would be tempting to put in ViewmasterApp but belong in ViewmasterCore
- Existing abstractions that are almost right: things to generalize rather than copy
- Tests that would need to change or be extended
- Decisions in ARCHITECTURE.md's decision log, or open questions (GitHub issues labeled
  `question`: `gh issue list --label question`), that constrain how this feature can be shaped
  or that it would quietly settle

Don't describe what exists in general; that's Agent 1's job. Focus on where the feature lands,
what it touches, and what goes wrong if the planner doesn't know about it.
```

---

## After agents complete

Synthesize the findings into a brief survey report: what exists that's relevant, what seams the
feature crosses, what constraints apply, which open question issues it touches, and
what the planner shouldn't have to rediscover. Write it to `$FEATURE_DIR/survey.md`.

Present the findings to Ken before handing off to `/speckit-plan`.
