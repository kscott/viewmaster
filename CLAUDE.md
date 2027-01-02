# Viewmaster — Claude Instructions

## Start every session

Read the session log before doing anything else:

```
~/Library/Mobile Documents/com~apple~CloudDocs/Productivity/session-log.md
```

Current ISO week only, resets each Monday, syncs across machines. Older weeks archive monthly at
`.../Productivity/Archive/session-logs/session-log-YYYY-MM.md`. Reconstruct context from it before
asking Ken to re-explain anything already there.

Then `gh issue list --label "new version"`: what Viewmaster is built on that has a new version (#123). If there are
any, tell Ken in your first reply, by name and version, and ask whether to take them. It's how he finds out.

## Before writing any code

Read these every session, without exception:

- `docs/spec.md`: the product. What Viewmaster is, the settled requirements and non-goals.
  Source of truth for product decisions; it holds only what's settled.
- `ARCHITECTURE.md`: how the app is built, the decision log, and the improvement backlog.
  Update it whenever something structural changes. The document is the memory across sessions.
- **The plan is GitHub, not files** (Ken, 2026-12-05): `gh issue list`, `gh api
  repos/kscott/viewmaster/milestones`. Each step is a milestone, in order; each requirement
  not yet built is an issue under its step. An undecided question is an issue labeled
  `question`; an unshaped idea is labeled `idea`. A question gets settled with Ken before
  anyone builds against it, and what's settled goes into `docs/spec.md`. New ideas and plans
  become issues, never edits to a file. Nothing leaves the plan by being left off it.

## New features require Spec Kit — no exceptions

Every new feature goes through Spec Kit (1.4.5) before any implementation code is written. Bug
fixes don't.

1. `/speckit-specify <feature>` — the spec: what and why, no implementation. Creates a numbered
   feature branch and a folder under `specs/`.
2. `/speckit-clarify` — settle ambiguities with Ken before planning.
3. `/speckit-survey` — two agents survey the codebase for existing patterns, seams and risks;
   writes `survey.md` into the feature folder. Ken reviews it before planning.
4. `/speckit-plan` — the technical plan: research, data model, contracts.
5. `/speckit-tasks` — ordered tasks from the plan.
6. `/speckit-implement` — build from the tasks.

**Changing what's already built** (Ken, 2026-12-13: "I want *a* process, and it to be
followed"). When Ken changes behavior an earlier feature settled:

1. Write the new rule into `docs/spec.md`, dated and attributed, saying what it replaces.
2. File it as an issue (or add it to one that covers it), quoting Ken.
3. Leave `specs/NNN-…` alone: it records what that feature set out to build.
4. Build it through the issue workflow below. A revision of built behavior doesn't run Spec
   Kit; anything that adds something new does.

`/critique` is the whole-codebase design review. It's a skeleton until a few features have
landed.

Both custom skills (`.claude/skills/speckit-survey`, `.claude/skills/critique`) carry a
**Targets** section listing the package targets. When a target is added, renamed or removed,
update both in the same commit. `critique`'s header comment lists what else to keep current.

Don't skip steps. "It's a small feature" is exactly when features get built wrong. Each feature
spec draws from `docs/spec.md`, the product spec; anything a feature spec settles that the
product spec left open gets written back into `docs/spec.md`.

Spec Kit was set up with `--script py`: the skills call `.specify/scripts/python/`, which uses
no `sed`. The `.specify/scripts/bash/` copies are installed too but unused, and they do call
`sed`. Never run them. On a Spec Kit upgrade, re-run `specify init --here --force
--integration claude --script py` and check `.claude/skills` still points only at the Python
scripts.

## What this project is

A native Mac app for reading a folder of Markdown files: a folder sidebar on the left, the
selected file rendered by Marked's engine (Apex) in Viewmaster's own look, an Inspector on the right, and an optional
terminal panel for running Claude Code beside the document. A viewer, with one exception:
checking off task-list items saves the change to the file. Single user (Ken), his own Macs.

## Coding standards — in this order

1. **[Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)**
   (Apple). Naming and API shape for everything, public Core API above all.
2. **[Airbnb Swift Style Guide](https://github.com/airbnb/swift)**. Style, patterns, Swift
   Testing conventions. It builds on the API Design Guidelines and never contradicts them.
   - Enforced by `scripts/lint` with Airbnb's own SwiftFormat and SwiftLint configs and tool
     binaries, pinned through the `airbnb/swift` package in `Package.swift`. `scripts/format`
     applies it. Don't hand-tune their configs; move the pin to change rules.
   - The guidance tools can't check is in the `swift` skill (`.claude/skills/swift/`, Airbnb's
     own AI skill, unmodified). It loads for any Swift edit; read the rule files it points to.
3. **Viewmaster's own rules**: the engineering expectations below, plus hard size and
   complexity limits in `.swiftlint-metrics.yml` that Airbnb leaves out.

Where they overlap, the stricter rule wins.

## Engineering expectations — held without being asked

Same bar as Get Clear. Single-user doesn't earn a lighter process.

**Core makes the decisions; the app draws them.** Anything that decides something (what kind
of file this is, how to render it, which line a checkbox lives on, what the overview lists) goes
in `ViewmasterCore`, which imports no AppKit or SwiftUI. `ViewmasterApp` builds views from Core's
answers. A conditional in a view that isn't about layout is logic that leaked out of Core.

**Design the interface before the implementation.** Define inputs and outputs. Write the test.
Then write the code.

**Flag quality issues proactively.** Long functions, duplicated patterns, logic in the wrong
target: say so without being asked.

**Update ARCHITECTURE.md when something changes.** Decision log for decisions made. Improvement
backlog for things noticed and not acted on.

**Every file has one job.** Before creating a file, write the one sentence that says what it
does; it becomes the file's header doc comment. `Helpers.swift` or `Utilities.swift` means the
job hasn't been named yet.

**Prefer pure functions.** Values in, value out. Side effects (disk, web view, process) stay
thin and late, at the edge.

**No duplication without a written reason.** Same logic in two places moves to one. Things that
look alike but mean different things stay separate, with a comment saying so.

**No dead code.** A stub that can't be implemented honestly gets deleted, call site and all.
Removed features take their code and tests with them in the same commit.

**New code conforms to existing code.** Read the nearest equivalent file first. A difference
from what exists needs a reason.

**No silent failures.** A file that can't be read, rendered or saved says so in the window.

**Apex plugins stay off.** Rendering never runs another program or fetches plugins.

**Time and the file system come in as parameters** in Core, so tests can pin them.

**Never write into the folder being viewed.** No settings, caches or indexes inside it. The only
write the app ever makes there is a checkbox toggle, and that changes exactly the `[ ]` / `[x]`
of one item and nothing else in the file.

## Testing discipline — held without exception

1. **Tests ship with the code.** New source file and its test file land in the same commit. Edge
   cases and bad input are first-class tests, not follow-ups.
2. **Framework is Swift Testing** (`import Testing`), run with `./scripts/test`. It comes with Xcode's
   tools; no Xcode project, no XCTest.
3. **One test file per source file**, named `<Source>Spec.swift`, mirroring the source layout.
4. **Structure:** a top-level `enum <Source>Spec` namespace for the type under test, nested
   `struct`s for scenarios (UpperCamelCase, e.g. `DelimitedFiles`), one `@Test` per behavior,
   one `#expect` / `#require` per `@Test`. No display-name strings on `@Test` or `@Suite`
   (Airbnb): the test *is* its name, a raw-identifier sentence about the behavior, not a
   restatement of the input: ``func `a .csv file is a comma-delimited table`()``. No two tests
   cover the same behavior. Unimplemented behavior gets a test asserting the current result,
   with "not yet supported" in its name. No `guard` or force unwraps in tests; use `#require`.
5. **Suites run in parallel.** No shared mutable state, no order dependence.
6. **No test depends on live system state**: not `~/Notes`, not the real Marked install, not the
   network. Tests use files they create in a temporary directory.
7. **Gates, enforced by the pre-push hook and CI.** Nothing merges red.
   - `./scripts/lint`: Airbnb's SwiftFormat and SwiftLint, then `.swiftlint-metrics.yml`,
     all strict. **Zero warnings.** Fresh code meets the rules outright: no
     `swiftlint:disable` comments (the script fails on any), and no loosening a config to make
     a violation go away. A limit that's genuinely wrong for the project changes in
     `.swiftlint-metrics.yml` with a comment saying why, and Ken agrees first.
   - `./scripts/coverage`: all tests, plus **98% line coverage over all the code**: Core, the app,
     the release tool and the page's own scripts (Ken, 2026-12-27: "why are we only maintaining
     quality on a subset of the code??"). Each of those is held to it on its own, so one can't
     make up for another (Ken, 2026-12-30). A drop in any of them from what `main` has is fixed before the merge,
     though it's still above the threshold (Ken, 2027-01-01: "dropping coverage in any section should be a signal to
     fix things"). The threshold rises when it can; it comes down, or leaves a part out, only on Ken's say-so. "Hard to test" is no
     reason to leave code out. Uncovered lines are a design signal: code that resists coverage
     usually wants a different interface or layer.
   - **The whole run stays fast** (Ken, 2026-12-27: "tests can't take this long going forward").
     Suites that use a window are `@Suite(.oneAtATime)`, and `scripts/run-tests.py` spreads them over
     several processes. A slow or stuck test is fixed, never skipped.
   - The hook lives in `.githooks/`. Enable it once per clone: `git config core.hooksPath .githooks`.
   - **Temporary, until #90 closes** (Ken, 2026-12-23): GitHub is short of Macs. If a PR's CI job
     still has no runner after 15 minutes (Ken, 2026-12-28, was 5), run every step of `.github/workflows/ci.yml` locally
     and merge if they all pass. The clean machine still gets its say: after a merge like that,
     CI on `main` must go green before the next merge. A CI job that ran and failed is red, never
     an exception.
   - **A small visual change with nothing else changed with it** (Ken, 2027-01-01, #146): a line, a color, a
     spacing. Once Ken has seen it, push with `VISUAL_TESTS="<pattern>" git push`, which runs lint and only the
     tests named, and merge without waiting for the PR's CI job. Name every suite that covers what changed.
     `scripts/check-visual-change` refuses files beyond the app's own views, the page's styles, tests and
     docs; whether the change is small and only visual is yours to judge, and in doubt it isn't. CI on
     `main` runs everything afterwards and must go green before the next merge.
8. **Anything user-visible gets a live review.** Build the app, run it, and Ken confirms it's
   what he wants. Green tests check that the code did what it was told; the live review checks
   that it was the right thing.

## Development workflow

One issue at a time on a local feature branch:

```bash
git checkout -b issue-N          # start
git push -u origin issue-N && gh pr create --draft   # PR titled "<title> (#N)", body "Closes #N"
# work, commit, push: CI runs on the PR
                                  # user-visible: ./scripts/build-app, open it, Ken reviews live
gh pr ready && gh pr merge --squash --delete-branch  # once Ken's OK and CI is green
git checkout main && git pull
```

One issue, one branch, one PR. Squash merges only: never a merge commit or a rebase merge.

`gh` CLI for all GitHub operations. `git push origin` to push.

## Build and test

Viewmaster needs Xcode's tools, always from the command line. The scripts choose them themselves
(`scripts/xcode-tools`), whatever the Mac is set to, and change no setting on it: Ken's other projects keep
the tools they have. A new script that builds, tests, checks or releases sources it first.

```bash
./scripts/format                  # apply Airbnb style
./scripts/lint                    # Airbnb style + Viewmaster limits; zero warnings
./scripts/coverage                # all tests + 98% of all the code covered
./scripts/test                    # tests only, window tests spread over processes (use over `swift test`)
```

**"plugin for module 'TestingMacros' not found" is never an answer on its own.** It happens
when a build gets the Command Line Tools instead of Xcode's, and it also hides real compile errors behind
it; in Get Clear, treating it as "known" did exactly that. When it appears: rebuild through
`./scripts/test` and confirm zero other errors and warnings before saying it's the toolchain.

```bash
swift build                       # debug build
./scripts/build-app               # signed release app → .build/Viewmaster.app
open .build/Viewmaster.app
./scripts/make-icon               # AppIcon.svg → AppIcon.icns; commit both
./scripts/release --dry-run       # notarized .dmg + appcast.xml in .build, no Release
./scripts/release                 # the same, published as GitHub Release v<VERSION>; Ken's OK first
```

**Releasing.** Raise `VERSION` above the last Release, and draft
`Distribution/release-notes/<VERSION>.md` yourself: what changed for someone using the app, not
for a developer. Never describe Viewmaster by another product ("like Marked"); matching Marked
is an internal requirement, not a selling point. Ken approves the notes by merging them; `scripts/release` refuses to run
without them. It signs the update with the Sparkle EdDSA key in primo's login keychain (backup
in `Secure Documents.dmg`); that key never goes in CI or a repo. The release's checks and feed
come from `viewmaster-release` (`Sources/ViewmasterRelease/`).

SwiftPM runs `git submodule update` on every dependency checkout (Apex, airbnb/swift), and
Git's submodule script uses `sed` internally. Ken's `sed` shim (`~/dotfiles/bin/sed`) lets
`git-submodule`'s own calls through as of 2026-11-29, so `swift package resolve` works in a
session. Any other `sed` stays blocked. Never route around the shim (PATH tricks, calling
`/usr/bin/sed`, editing it); a change to it is Ken's decision.

## Key files

| File | Purpose |
|---|---|
| `docs/spec.md` | Product spec — read every session |
| `ARCHITECTURE.md` | Structure, decisions, backlog — read every session |
| `docs/mockups/` | Clickable HTML mockups used to settle UI questions |
| `Sources/ViewmasterCore/` | All decisions, framework-free |
| `Sources/ViewmasterApp/` | SwiftUI/AppKit app; `Info.plist` lives here |
| `Sources/ViewmasterRelease/` | `viewmaster-release`: release checks and the Sparkle feed |
| `Distribution/release-notes/` | Approved notes, one file per version |
| `scripts/build-app` | Builds, bundles and signs `Viewmaster.app`, Sparkle embedded |
| `scripts/release` | Notarized `.dmg`, signed feed, GitHub Release |
