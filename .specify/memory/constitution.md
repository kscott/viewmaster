# Viewmaster Constitution

Rules every feature, plan and task is checked against. When a feature spec, plan or task conflicts
with this document, this document wins. `docs/spec.md` says what the product is; this says what no
feature may break. `CLAUDE.md` holds the working mechanics (commands, test layout, branch flow) and
must stay consistent with it.

## Core Principles

### I. Marked's engine, Viewmaster's look

A Markdown file renders with Apex, the engine Marked uses, with Marked's settings. HTML that
differs from what Apex gives Marked for the same file is a bug, not a style choice. No feature
adds its own Markdown pre- or post-processing that Marked doesn't do. How the page looks is
Viewmaster's own: its themes, styles and feel, not Marked's.

Why: Ken, 2026-12-05: "when I said rendering matches marked, I didn't actually mean for that to
be literal. I want the same markdown render engine, but want my own themes/styles/feels."

### II. A viewer, not an editor

The app never writes into the folder being viewed. No settings, caches, indexes or lock files
there; app state lives in the app's own storage. The one write is a task-list checkbox toggle,
and it changes exactly the `[ ]` / `[x]` of one item: no reformatting, no other bytes, so the git
diff is that one character. If the file changed on disk since it was rendered, the app reloads
before saving and never overwrites.

A feature that edits, creates, renames or moves files in the folder is out of scope. It needs a
change to `docs/spec.md` and to this principle first.

Why: `~/Notes` is a git repo edited by other tools. nvALT's `Notes & Settings` file is what happens
when a viewer writes where it shouldn't.

### III. Core decides, the app draws

Every decision lives in `ViewmasterCore`: what kind of file this is, how it renders, which line a
checkbox is on, what a folder overview lists, what the Inspector shows. Core imports no AppKit or
SwiftUI. `ViewmasterApp` builds views from Core's answers. A conditional in a view that isn't
about layout is logic in the wrong target and moves to Core.

Core is pure where it can be: values in, value out. Time and the file system come in as
parameters. Side effects (disk, web view, process, file watching) stay thin, at the edge.

Why: a decision in Core is tested by itself, with values in and a value out. The same decision in a
view takes a whole window to test, and is easy to miss by eye.

### IV. Native Mac behavior

The app behaves like a Mac app: full keyboard navigation, standard window, menu and full-screen
behavior, light and dark mode, Finder conventions (Open With, Get Info, Show in Finder). Where
macOS has a standard command or shortcut, the app uses it (⌃⌘S hides the sidebar). A new
shortcut doesn't shadow a system one.

Why: a custom control that half-works like the native one is worse than the native one.

### V. No silent failures

A file that can't be read, rendered, watched or saved says so in the window, with the file's
name and what went wrong. A failed checkbox save leaves the checkbox showing what's on disk. A
blank pane, a stale render or a swallowed error is a bug.

Why: a viewer that quietly shows old content gets trusted when it shouldn't be.

### VI. Tests ship with the code

Behavior is designed interface first: inputs, outputs, the test, then the code. A new source file
and its `<Source>Spec.swift` land in the same commit. Edge cases and bad input are first-class
tests. Tests use Swift Testing only, run in parallel, and touch nothing outside a temporary
directory they create: not `~/Notes`, not the installed Marked, not the network. Test structure
follows `CLAUDE.md`.

Why: the coverage gate only means something if the tests are real and independent.

### VII. Live review for anything visible

Green tests aren't acceptance. Any user-visible change is built with `./scripts/build-app`, run,
and confirmed by Ken before its issue closes.

Why: tests check the code did what it was told. Only the live review checks it was the right
thing.

## Technical Constraints

- **Toolchain.** Swift package, built with SwiftPM and Xcode's tools, from the command line. The scripts
  choose them and change no setting on the Mac. No Xcode project, no XCTest.
- **Platform.** macOS 27 minimum, Apple Silicon. No availability checks below it.
- **Distribution.** Not sandboxed (the embedded terminal runs a real shell). Signed with Ken's
  Developer ID and notarized. Development happens on primo; other Macs get the notarized app,
  never a dev checkout.
- **Dependencies.** Every Swift code dependency is a pinned Swift package. Bundled web files
  (CSS, JavaScript) are vendored, with their version, source and license recorded beside them. A
  new dependency of either kind is a decision logged in `ARCHITECTURE.md` with its reason and
  license. Lint and format tools come from the
  pinned `airbnb/swift` package, not Homebrew.
- **Standards.** Swift API Design Guidelines, then the Airbnb Swift Style Guide, then
  `.swiftlint-metrics.yml`. The stricter rule wins.
- **One job per file.** Every file opens with a doc comment saying its job in one sentence. No
  `Helpers` or `Utilities`. No duplicated logic without a comment saying why. No dead code: a
  removed feature takes its code and tests with it.

## Development Workflow and Quality Gates

- **Spec Kit for every feature.** specify → clarify → survey → plan → tasks → implement, no step
  skipped. Bug fixes don't need it.
- **Open questions get settled first.** A feature that depends on an open question (a GitHub
  issue labeled `question`) settles it with Ken and writes the answer into `docs/spec.md` before
  the plan.
- **Gates.** `./scripts/lint` passes with zero warnings and no `swiftlint:disable`. `./scripts/coverage`
  passes with 98% line coverage or higher over all the code (Core, the app, the release tool and the
  page's scripts), and over each of those on its own. The pre-push hook and CI both enforce them;
  nothing merges red. The threshold rises when it can, and drops or leaves a part out only on Ken's
  say-so. A lint limit changes only with Ken's agreement and a comment saying why. One exception: a small
  visual change with nothing else changed with it runs lint and its own tests before the push, and
  merges without waiting for its CI job; CI on `main` still runs everything (Ken, 2027-01-01).
- **Constitution Check.** Every plan checks itself against principles I–VII. A violation is
  either redesigned away or written up in the plan's Complexity Tracking table with why the
  simpler option fails. Ken approves any recorded violation.
- **Architecture record.** A structural decision goes into the `ARCHITECTURE.md` decision log in
  the same commit; something noticed and not acted on goes into its backlog.

## Governance

This constitution outranks feature specs, plans and tasks. Amending it takes Ken's approval, a
version bump, and an updated `Last Amended` date, in one commit. Anything that depends on the
change (`CLAUDE.md`, the skills' Targets sections, `docs/spec.md`) is updated in the same commit.

Versioning: MAJOR when a principle is removed or redefined so existing work no longer complies;
MINOR when a principle or section is added or materially expanded; PATCH for wording and
clarifications.

Compliance: `/speckit-plan` runs the Constitution Check, `/speckit-analyze` flags conflicts with it,
and `/critique` reviews the whole codebase against it once features have landed.

**Version**: 2.4.1 | **Ratified**: 2026-11-29 | **Last Amended**: 2027-01-01
