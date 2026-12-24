# Implementation Plan: Find in the page

**Branch**: `issue-71` | **Date**: 2026-12-23 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/004-find-in-page/spec.md`; survey in
[survey.md](survey.md); a throwaway trial build Ken used on 2026-12-23.

## Summary

Viewmaster gets its own compact find bar, made of standard Mac controls, in the pane's top
accessory under the title bar. Core turns the search text and options into a pattern, steps
through the matches, words the count, and keeps the recent searches. A new page script finds the
pattern in the text as it reads on screen and highlights it with the web's own highlight feature,
which leaves the page's content alone. The Edit > Find commands act on the window in front.

## Technical Context

**Language/Version**: Swift 6, SwiftPM, Command Line Tools only; plain JavaScript in the page.

**Primary Dependencies**: none new. AppKit (`NSSearchField`, `NSSplitViewItemAccessoryViewController`),
WebKit (CSS Custom Highlight API, `obscuredContentInsets`).

**Storage**: none. The search text is on the system's find pasteboard; options and recent searches
live with the window and go when it closes.

**Testing**: Swift Testing for Core. The bar, page script and menus by live review, after a check in
the whole app (research R7).

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: each keystroke answered within 50 ms on a page of a million characters,
about the size of Ken's longest notes (SC-002).

**Constraints**: Core imports no AppKit; nothing written to the viewed folder; what a page may load
doesn't loosen; no sound; no `@State`.

**Scale/Scope**: one bar per folder window, one menu.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Rendering untouched. Highlights are painted over the page's text; no element is added or changed. | Pass |
| II Viewer, not editor | Nothing is written to the folder (FR-009). No Replace. | Pass |
| III Core decides | Pattern, options and defaults, stepping and wrapping, the count's words, recent searches and what can be searched are Core. The page script only looks and paints. | Pass |
| IV Native Mac | The bar isn't the system's find bar: see Complexity Tracking. Its controls, menu, shortcuts and shared search text are the Mac's. | Pass, with Ken's OK |
| V No silent failures | "Not found" when there's none. If the page script fails, the bar says so instead of showing an old count. | Pass |
| VI Tests ship with the code | A spec per new Core file. | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/004-find-in-page/
├── spec.md, survey.md, plan.md, research.md, data-model.md, quickstart.md
├── contracts/core-api.md, contracts/page-script.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

```text
Sources/ViewmasterCore/
├── FindOptions.swift        new: how a search matches, and the defaults
├── FindPattern.swift        new: search text and options as the pattern the page looks for
├── FindPosition.swift       new: which match is current, stepping, and the count's words
├── RecentSearches.swift     new: earlier searches, each once, latest first
├── PaneContent.swift        + whether what's showing can be searched
├── ThemeFiles.swift         + the find script
├── PageBuilder.swift        + links the find script
└── Resources/Theme/
    ├── find.js              new: finds a pattern in the page's text and highlights it
    └── viewmaster.css       + highlight colors, light and dark
Sources/ViewmasterApp/
├── FindBarController.swift  new: the bar's controls and its search menu
├── PageFinder.swift         new: one window's search: runs it in the page, keeps options and place
├── FindPasteboard.swift     new: the search text shared with other windows and apps
├── FindCommands.swift       new: Edit > Find
├── FolderSplitViewController.swift  + hosts the bar; closes it when another document shows
├── FrontFolderWindow.swift  + the front window's finder, so the menu knows what to dim
├── PageView.swift           + tells the finder when the page is ready, updated, or its selection changes
└── ViewmasterApp.swift      + the Find commands
Tests/ViewmasterCoreTests/
├── FindOptionsSpec, FindPatternSpec, FindPositionSpec, RecentSearchesSpec   (new)
└── PaneContentSpec, ThemeFilesSpec, PageBuilderSpec                         (changed)
```

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't
change. In the same work: `ARCHITECTURE.md` gets the module table and a decision log entry on why
the bar is our own.

## Complexity Tracking

| Item | Why needed | Simpler alternative rejected because |
|---|---|---|
| Our own find bar, not the system's (principle IV) | The system's bar must highlight and step through the page. | In the trial `NSTextFinder` counted matches but never highlighted or stepped through them with search-as-you-type on (research R1). Ken approved our own, 2026-12-23. |

## Open items for implement

- Marking a very large number of matches without a stall (R4): the approach is chosen, not measured.
- Whether the page should shift when the bar opens partway down a note (R3): Ken's live review.
- Full screen: the trial's bar stays compact and clear of the page, but the title bar above it is
  darker than the bar's strip, where in a window they match. Check whether the title bar already does
  that in full screen without the find bar; if it's the find bar's doing, fix it.
- The search menu needs a separator above Clear Recent Searches, which reads as another search
  without one.
