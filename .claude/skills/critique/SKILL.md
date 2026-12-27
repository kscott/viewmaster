---
name: "critique"
description: "Whole-codebase design critique. Launches exploratory agents to surface patterns, design weaknesses and missing abstractions, using recent changes as orientation, not as a search target."
argument-hint: "Optional area to orient toward"
metadata:
  author: "kscott"
  source: "adapted from get-clear .claude/commands/critique.md"
user-invocable: true
---

<!--
SKELETON. Ported from Get Clear's /critique and cut down to Viewmaster's current shape: two
targets, no features yet. Not worth running until a few features have landed; with two source
files there's nothing to find.

Keep it current as the project grows. In the same commit as the change:
- A target added, renamed or removed → update "Targets" below (and the same section in
  .claude/skills/speckit-survey/SKILL.md).
- A new layer rule in ARCHITECTURE.md (e.g. a rendering or file-system boundary) → add the
  matching question to Agent 2.
- A new kind of test (UI tests, snapshot tests) → add it to Agent 3.
- A recurring finding Ken wants checked every time → add it as an explicit question.
Get Clear's version has a question about the product's past shape (five repos → one suite).
Viewmaster will grow its own version of that; add it when one appears.
-->

## User Input

```text
$ARGUMENTS
```

Consider the user input before proceeding (if not empty).

## Targets

- `ViewmasterCore` (`Sources/ViewmasterCore/`): every decision, no AppKit or SwiftUI
- `ViewmasterApp` (`Sources/ViewmasterApp/`): SwiftUI/AppKit views; draws what Core decides
- `ViewmasterRelease` (`Sources/ViewmasterRelease/`): `viewmaster-release`, `scripts/release`'s way into Core's release decisions; parses arguments, decides nothing
- `ViewmasterCoreTests` (`Tests/ViewmasterCoreTests/`): Swift Testing, one `*Spec.swift` per Core file
- `ViewmasterAppTests` (`Tests/ViewmasterAppTests/`): Swift Testing on the app's own windows, through `TestWindow`
- `ViewmasterReleaseTests` (`Tests/ViewmasterReleaseTests/`): Swift Testing on the release tool

Docs every agent reads first: `docs/spec.md`, `ARCHITECTURE.md`, `CLAUDE.md`.

## Gates first

Run the mechanical checks before launching any agent, and report the results at the top of
the critique:

1. `./scripts/lint` — must be clean. Any warning or error is a finding.
2. `./scripts/coverage` — all the code, and Core on its own, must be at or above 98%. Report per-file coverage;
   any file under 100% gets its uncovered lines named, as a design signal.
3. `grep -rn "swiftlint:disable" Sources Tests` — must be empty.
4. Every file in `Sources/ViewmasterCore/` has a matching `Tests/ViewmasterCoreTests/*Spec.swift`.

The pre-push hook and CI already block failures here, so a failing gate means something got
around them. Say how.

## Standards the agents check

From `CLAUDE.md`'s engineering expectations: one job per file (named in its header doc comment),
pure functions with side effects at the edge, no duplication without a written reason, no dead
code, new code conforming to existing code, no silent failures, no network, time and file
system passed into Core as parameters, and nothing written into the viewed folder except a
checkbox toggle. Paste this list into each agent's prompt.

## Outline

Run `git diff HEAD~1..HEAD --name-only` to see which areas were recently touched. Use them to
orient the agents, not to constrain them. The agents explore the whole codebase, looking for
what the recent work makes you wonder about, not for things similar to it.

Launch three agents in parallel, filling in the recent files, the Targets section and the docs
list in each prompt.

---

### Agent 1 — Pattern survey

Prompt:

```
You are doing a design review of Viewmaster, a native Mac viewer for a folder of Markdown
files (Swift package, SwiftUI, Apex for rendering).

Before surveying any code, read: docs/spec.md, ARCHITECTURE.md, CLAUDE.md.

Targets: <paste the Targets section>

Recent work touched these areas: $RECENT_FILES

Do NOT review that work. Do NOT look for things similar to it. Use it only to orient yourself,
then step back and survey broadly.

Your questions:
- What concepts appear in more than one place without a shared abstraction?
- What parameter groups travel together across functions without a type to hold them?
- What implicit concepts exist in the code that no type or function is named after?
- Where would a new type, protocol or function make two or more things simpler?
- Where does the code drift from the product in docs/spec.md: behavior the spec doesn't ask
  for, or a settled requirement the code half-meets?

The most valuable finding is not a problem; it's an unnamed concept that wants to become a type
or protocol. What would you call it? What would it own? Who would depend on it?

Don't look for bugs. Report the most interesting findings, unexpected connections first.
```

---

### Agent 2 — Layer health

Prompt:

```
You are auditing the Core/App split in Viewmaster.

Before surveying any code, read: docs/spec.md, ARCHITECTURE.md, CLAUDE.md.

Targets: <paste the Targets section>

Survey ALL of it, not just recently changed files.

In ViewmasterApp, look for:
- Conditionals that aren't about layout: decisions that leaked out of Core
- Logic that would be testable if it lived in ViewmasterCore
- Concepts the app handles that Core has no name for

In ViewmasterCore, look for:
- Functions that do more than one thing
- Types carrying data that doesn't belong together
- Any import of AppKit, SwiftUI or WebKit (Core must stay framework-free)

Check the hard rules in CLAUDE.md:
- Nothing writes into the viewed folder except a checkbox toggle, and a toggle changes only
  that item's [ ] / [x]

Report findings as design signals. Note where the same issue appears in more than one place.
```

---

### Agent 3 — Tests as a design signal

Prompt:

```
You are surveying Viewmaster's tests for design signals, not to report a coverage number.

Before surveying any code, read: docs/spec.md, ARCHITECTURE.md, CLAUDE.md.

Targets: <paste the Targets section>

Look for:
- Core source files with no matching *Spec.swift
- Functions or branches that look structurally hard to test (complex setup, side effects mixed
  with decisions)
- Spec files that test more than one source file's behavior, or break the one-assertion-per-test
  rule
- Tests that depend on live state (~/Notes, the installed Marked, the network), which CLAUDE.md
  forbids
- Patterns in what is NOT tested: are the gaps clustered around one kind of logic?

Hard-to-test code usually means the code is in the wrong layer, has the wrong interface, or is
doing two jobs. Report those signals, not just the gaps.
```

---

## After agents complete

Aggregate the findings. For each one:
- What was found and where
- What design question it raises
- Whether it warrants action. Don't implement anything without Ken's direction.

Present findings as a conversation, not a task list. The goal is things worth discussing, not
a backlog.
