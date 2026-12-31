# Implementation Plan: Hidden files on demand

**Branch**: `issue-54` | **Date**: 2026-12-30 | **Spec**: [spec.md](spec.md)

**Input**: [spec.md](spec.md), [survey.md](survey.md) and [research.md](research.md).

## Summary

Core reads everything in a folder and leaves hidden items out when it makes the sidebar's rows, by a choice each window
keeps. ⌘⇧. and a View menu item change the choice. `.git` is recognized by its path in one place, which the sidebar,
links, the Open dialog and the page all ask.

## Technical Context

**Language/Version**: Swift 6, SwiftPM.

**Primary Dependencies**: none new.

**Storage**: one optional field in the window state already kept in the app's settings.

**Testing**: Swift Testing. Core with values and temporary folders; the app through its own window and menus.

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: hidden items within a second of ⌘⇧. in this project (SC-002). Reading them measures about 5 ms.

**Constraints**: the sidebar never empties or jumps when the choice changes; no chevron is ever wrong; state stored
by the current version still opens every window.

**Scale/Scope**: one choice per window, one menu item.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Rendering doesn't change. | Pass |
| II Viewer, not editor | The choice is in the app's settings, nothing in the folder. | Pass |
| III Core decides | What's listed, what's git's, what can be selected and when rows are ready are Core's. The app draws, and keeps the sidebar's place. | Pass |
| IV Native Mac | Finder's shortcut, and a menu item for it. The Open dialog keeps its own ⌘⇧. | Pass, once tried |
| V No silent failures | A link into `.git` and a page asked for there both say so. Clicking the dimmed row does nothing, as Ken chose. | Pass |
| VI Tests ship with the code | Listed in [contracts/core-api.md](contracts/core-api.md). | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/010-hidden-files/
├── spec.md, survey.md, research.md, plan.md, data-model.md, quickstart.md
├── contracts/core-api.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

In [Core](../../Sources/ViewmasterCore):

| File | Change |
|---|---|
| `GitFiles.swift` | New: whether a path is git's own |
| [FolderItem.swift](../../Sources/ViewmasterCore/FolderItem.swift) | Says whether it's hidden, and whether it's git's |
| [FolderListing.swift](../../Sources/ViewmasterCore/FolderListing.swift) | Sorts everything; a second step picks what a window lists |
| [FolderContents.swift](../../Sources/ViewmasterCore/FolderContents.swift) | `closed`, for git's; the "Empty folder" note moves to `Outline`, which knows what's listed |
| [FolderTree.swift](../../Sources/ViewmasterCore/FolderTree.swift) | Holds hidden items; never reads git's |
| [WindowState.swift](../../Sources/ViewmasterCore/WindowState.swift) | The window's choice |
| [Outline.swift](../../Sources/ViewmasterCore/Outline.swift) | Leaves hidden items out, or adds them once they're ready; reads the folders above the selection |
| [OutlineRow.swift](../../Sources/ViewmasterCore/OutlineRow.swift) | Says whether it can be selected |
| [SelectionPreview.swift](../../Sources/ViewmasterCore/SelectionPreview.swift) | Counts what's listed; refuses git's files first |
| [PaneContent.swift](../../Sources/ViewmasterCore/PaneContent.swift) | The words for git's files; whether a page is a folder's counts |
| [FileFacts.swift](../../Sources/ViewmasterCore/FileFacts.swift), [LinkTarget.swift](../../Sources/ViewmasterCore/LinkTarget.swift), [StatusLine.swift](../../Sources/ViewmasterCore/StatusLine.swift) | A kind for git's files, and what a link to one says |

In the [app](../../Sources/ViewmasterApp):

| File | Change |
|---|---|
| `HiddenItemsItem.swift` | New: View > Show Hidden Files, for the window in front |
| [ViewmasterApp.swift](../../Sources/ViewmasterApp/ViewmasterApp.swift) | Puts it in the View menu, after the sidebar's item |
| [FolderWindowModel.swift](../../Sources/ViewmasterApp/FolderWindowModel.swift) | Changes the choice; asks for a page of counts again |
| [SidebarOutlineController.swift](../../Sources/ViewmasterApp/SidebarOutlineController.swift) | Keeps the top row at the top when rows come and go; never highlights a row that can't be selected |
| [SidebarCells.swift](../../Sources/ViewmasterApp/SidebarCells.swift) | Dims a row that can't be selected, icon and name, and tells VoiceOver it's unavailable |
| [PageNavigator.swift](../../Sources/ViewmasterApp/PageNavigator.swift) | Says in the status bar that a link leads into `.git` |

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't change.
[ARCHITECTURE.md](../../ARCHITECTURE.md) gets the module table and a decision log entry in the same work.
[docs/spec.md](../../docs/spec.md) already has what Ken settled.

## How it fits together

- **⌘⇧.** changes the window's choice, and the model asks `Outline` for rows again. Folders already read answer at once;
  the rest are read in the background and join when they're ready.
- **The page** isn't asked for again unless it's a folder's counts.
- **A selection that isn't listed** already works: the page is made from disk and no row is highlighted. Hiding while
  reading a hidden file is the same state.
- **`.git`** is given as closed without being read, so its row is ready at once and nothing inside is ever listed.

## Complexity Tracking

Nothing to justify.

## Open items for implement

- **⌘⇧. with the Open dialog in front** comes first, in a throwaway build, since it could change how the menu item
  works. It needs the screen for a minute.
- **Images and includes inside `.git`** that a note names still load. Nobody writes one, and blocking them would put a
  check in how every page is served.
- **#81** isn't settled here: a deleted hidden note says what a deleted note says today.
