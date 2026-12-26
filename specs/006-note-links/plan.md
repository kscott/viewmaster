# Implementation Plan: Links between notes

**Branch**: `issue-40` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/006-note-links/spec.md`; survey in [survey.md](survey.md); a
throwaway trial build, results in [research.md](research.md).

## Summary

Core decides what a clicked link leads to from its address and what's on disk: show it here, open a window, open
its app, show it in Finder, or say it's missing. Core also keeps each window's trail, which Back and Forward move
through. The page is asked for its place as he leaves it, so going back lands on the same line. A status bar below
the page shows the path, where a link goes, and what couldn't be found; the title bar keeps the name and gets the
arrows.

## Technical Context

**Language/Version**: Swift 6, SwiftPM, Command Line Tools only; plain JavaScript and CSS in the page.

**Primary Dependencies**: none new. UniformTypeIdentifiers, already used in Core.

**Storage**: whether the status bar shows, in the app's settings. The trail isn't stored.

**Testing**: Swift Testing for Core. The toolbar, status bar and page script by live review, after Claude walks the
same steps in the built app.

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: a linked note shows as fast as one clicked in the sidebar, however deep it is (SC-004).

**Constraints**: Core imports no AppKit; nothing written to the viewed folder; the title bar stays AppKit's own; no
`@State`; `FolderWindowModel` is near its size limit.

**Scale/Scope**: one trail and one status bar per window.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Apex's HTML is untouched; links are decided when clicked. | Pass |
| II Viewer, not editor | Nothing is written in the folder (FR-011). | Pass |
| III Core decides | The target, the trail, the words in the bar and the title are Core. The app opens, shows and draws. | Pass |
| IV Native Mac | AppKit's navigation item and path control; Safari's and Finder's shortcuts and names. | Pass |
| V No silent failures | A broken link says so, except with the status bar hidden. | Ken's exception, below |
| VI Tests ship with the code | A spec for each new Core file; more in the changed ones. | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/006-note-links/
├── spec.md, survey.md, research.md, plan.md, data-model.md, quickstart.md
├── contracts/core-api.md, contracts/page-script.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

```text
Sources/ViewmasterCore/
├── FileFacts.swift          new: what the disk says about one path
├── LinkTarget.swift         new: what a click on a link does; replaces LinkPolicy.swift
├── PageStart.swift          new: where a page starts
├── Trail.swift              new: what a window has shown, and moving through it
├── StatusLine.swift         new: what the status bar shows
├── FolderReader.swift       + facts about one path
├── RenderedPage.swift, SelectionPreview.swift   + the page's file; notes the tree hasn't listed
├── WindowTitle.swift        the name alone
├── OpenFolders.swift, LaunchPlan.swift          each window gets its own state back
├── InitialWindowFrame.swift 750 points at the narrowest
└── Resources/Theme/viewmaster.js                + place, start, the link pointed at
Sources/ViewmasterApp/
├── PageNavigator.swift      new: one window's trail and what follows a link, as PageFinder is for Find
├── StatusBar.swift          new: AppKit's path control, or a line of text
├── TrailItems.swift         new: Back and Forward in the menu bar
├── TrailToolbarItem.swift   new: the arrows
├── FolderWindowModel.swift  + tells the navigator what was selected, and how
├── PageView.swift           hands every link to the navigator; pages begin at a PageStart
├── FolderWindowController.swift, FolderSplitViewController.swift   + the arrows; the page column's minimum
├── PaneView.swift           + the status bar under the page
├── AppDelegate.swift        + a window can ask for another; its own folder check goes
└── ViewmasterApp.swift      + the menu items
Tests/ViewmasterCoreTests/
├── FileFactsSpec, LinkTargetSpec, PageStartSpec, TrailSpec, StatusLineSpec   (new)
└── FolderReaderSpec, SelectionPreviewSpec, WindowTitleSpec, OpenFoldersSpec, LaunchPlanSpec   (changed)
```

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't change. In the same
work, `ARCHITECTURE.md` gets the module table and decision log entries: how links are decided, why the trail is
the app's own, and the path moving from the title to the status bar.

## How it fits together

- **A click** goes page → `PageNavigator` → `LinkTarget`, and the navigator does what it says. The web view decides
  nothing.
- **Leaving a page**, by any way, asks the page for its place first, then moves. The trail gets the answer; if the
  page doesn't answer, it keeps the last reported place.
- **Going back** selects the entry's item, as a click would, and starts the page at the entry's place.
- **Within one note**, a heading, the top or an earlier place is a scroll, never a reload.
- **The menus** ask the front window's navigator, as Find's do. Back and Forward go in a Go menu, as in Finder.
- **The arrows** are dimmed from the same two answers as the menu items.

## Tests that matter most

- Every kind of link in the trial's table leads where the spec says.
- Nothing that would run is ever handed to the Mac to open.
- The trail skips notes he passed and keeps the place of each visit.
- A note in folders not yet read, a hidden one, and one in different capitals all show.
- Two windows on one folder come back as they were.

## Complexity Tracking

| Violation | Why | Simpler option, and why not |
|---|---|---|
| V: with the status bar hidden, a broken link does nothing he can see | Ken, 2026-12-25: "lose the functionality if it is hidden" | Showing the bar for the message alone: offered, and he chose this |

## Open items for implement

- **Right-click > Open Link** wasn't tried in the trial; the walk-through does.
- **750 points** was measured in steps of 20. Measure again with the real arrows and find bar.
- **The shortest pause that counts** as reading a note: 1 second, to be judged live.
