# Implementation Plan: Look and feel, the basics

**Branch**: `issue-75` | **Date**: 2026-12-05 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/003-look-and-feel-basics/spec.md`; survey in
[survey.md](survey.md); mockup `docs/mockups/window-top.html`.

## Summary

The sidebar moves from a SwiftUI `List` to AppKit's `NSOutlineView` in source-list style, which
gives the system's row sizes, a leading disclosure with its own click, and a selection we set
(ending the #21 workaround). Core gains the opened folder's own row above the tree, a
disclosure-only toggle, keys that reach the folder row, a symbol per file kind, the window title
as a path, and a remembered page place. The sidebar is the system's glass with a wash of the
page's color; icons take the accent, or Viewmaster's own under Multicolor. The title follows the
selection; Settings becomes a grouped form whose chooser is a sheet; new windows cascade.

## Technical Context

**Language/Version**: Swift 6, SwiftPM, Command Line Tools only.

**Primary Dependencies**: none new. AppKit (`NSOutlineView`), WebKit (a script message handler).

**Storage**: the app's own `UserDefaults` (`openFolders`), gaining an optional page place per
window. Nothing in the viewed folder.

**Testing**: Swift Testing; Core specs on temporary folders and in-memory values.

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: accent and Sidebar icon size changes show within a second (SC-002); a
folder of a few hundred files scrolls and expands without a visible pause, as today.

**Constraints**: Core imports no AppKit; never writes into the viewed folder; old stored window
state must still decode.

**Scale/Scope**: one user, `~/Notes` (a few hundred files), three screens.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Rendering untouched. The page script gains a scroll report; it changes nothing Apex produced. | Pass |
| II Viewer, not editor | The page place is stored in the app's defaults (FR-014). | Pass |
| III Core decides | Folder row, disclosure, keys, symbol per kind, title text, page place, theme colors are Core; the outline view, title label and glass wash only draw. The icon conditional in `SidebarView.swift:89` moves to Core. | Pass |
| IV Native Mac | `NSOutlineView` source list, system symbols, AppKit cascade, sheet chooser, grouped form. | Pass |
| V No silent failures | A missing symbol name falls back to `doc`; a place for a gone file isn't restored and the pane already says the file is gone. | Pass |
| VI Tests ship with the code | A spec per new Core file; changed specs listed below. | Pass |
| VII Live review | quickstart.md, fifteen steps, three screens, light and dark. | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. `SidebarView.swift` is replaced, not grown. | Pass |

Re-checked after Phase 1: no change.

Coverage: the constitution's floor is 95%; `scripts/coverage` gates at 98%; Core is at 99.3%.
Ken, 2026-12-05: no amendment; any drop from the current level is reported even above the
gates.

## Project Structure

### Documentation (this feature)

```text
specs/003-look-and-feel-basics/
├── spec.md, survey.md, plan.md, research.md, data-model.md, quickstart.md
├── contracts/core-api.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

```text
Sources/ViewmasterCore/
├── OutlineRow.swift          + .folder row; marker documented as leading
├── Outline.swift             + folder row in rows; toggled; keys reach the folder row; children(of:in:)
├── WindowTitle.swift         new: the title as a path from the opened folder
├── SidebarSymbol.swift       new: a system symbol per file kind
├── PagePlace.swift           new: where Ken was in a file, and whether to restore it
├── WindowState.swift         + optional place
├── Theme.swift               + page colors, sidebar tint, Viewmaster's accent
└── Resources/Theme/viewmaster.js   + debounced scroll report
Sources/ViewmasterApp/
├── SidebarOutlineController.swift  new: the NSOutlineView sidebar, data source and delegate over Core
├── SidebarCells.swift              new: the row cell (symbol, name, link badge) and the marker row view
├── SidebarView.swift               removed (its LinkBadge and AliasArrow move to SidebarCells)
├── FolderSplitViewController.swift sidebar item hosts SidebarOutlineController; glass wash behind it
├── FolderWindowModel.swift         - highlightedPath/listDidHighlight; + didToggle, didScroll, title
├── FolderWindowController.swift    title and representedURL follow the selection; cascade; title label if needed (R3)
├── PageView.swift                  + scroll message handler; restore after didFinish on a new document
├── PaneView.swift                  passes the place through to PageView
├── SettingsView.swift              grouped form; sheet chooser
└── AppDelegate.swift               cascade from the window in front
Tests/ViewmasterCoreTests/
├── OutlineSpec, OutlineRowSpec, WindowStateSpec, OpenFoldersSpec, ThemeSpec   (changed)
└── WindowTitleSpec, SidebarSymbolSpec, PagePlaceSpec                          (new)
```

**Structure Decision**: no new target. The Targets sections of the survey and critique skills
don't change. Records in the same work: `ARCHITECTURE.md` decision log (the `NSOutlineView`
sidebar, ending the #21 workaround; tinted glass; title as a path; page place in window state),
its backlog entries for `NSOutlineView`, window cascade and the app-modal chooser closed, and
the module table.

## Complexity Tracking

| Item | Why needed | Simpler alternative rejected because |
|---|---|---|
| Page colors in both the stylesheet and `Theme` | The sidebar wash is drawn by AppKit, which can't read CSS. | Reading CSS at draw time: a parser for one value. A `ThemeSpec` test checks the two agree. |

## Open items for implement

- R3: confirm whether AppKit truncates a long window title in the middle; if not, the title
  label in the toolbar.
- R6: Multicolor detection through `AppleAccentColor`; fallback a prebuilt `Assets.car`.
- R5: if the wash over the sidebar's glass reads wrong live, a glass view of our own with
  `tintColor`.
- R1: the padlock and U-turn at the trailing edge (Ken, 2026-12-08); check them at all three
  Sidebar icon sizes.
