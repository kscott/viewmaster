# Implementation Plan: Text files

**Branch**: `issue-57` | **Date**: 2026-12-26 | **Spec**: [spec.md](spec.md)

**Input**: [spec.md](spec.md), the survey in [survey.md](survey.md), and measurements in [research.md](research.md).

## Summary

Core turns a text file into a fragment, and the page Viewmaster already builds shows it: highlighted source, a
table, or a picture. One answer, "Viewmaster shows this", decides what the sidebar, a link and the Open dialog do.
Reading and rendering move off the main thread for every file, notes included, with a spinner when it takes a while.
Long coloring runs beside the page, so the text can be read meanwhile.

## Technical Context

**Language/Version**: Swift 6, SwiftPM, Command Line Tools only; plain JavaScript and CSS in the page.

**Primary Dependencies**: none new. The bundled highlight.js 11.10.0 has every language needed.

**Storage**: none. Show Source isn't remembered.

**Testing**: Swift Testing for Core. The page scripts, spinner and menus by live review, after Claude walks the same
steps in the built app.

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: a code file of ordinary size shows as fast as a note (SC-003), already colored. Another file can
always be picked, and shows right away.

**Constraints**: Core imports no AppKit; nothing written to the viewed folder; listing a folder never opens its files;
Apex renders one note at a time; `FolderWindowModel` is near its size limit.

**Scale/Scope**: text up to 100 MB; the limits are in [research.md](research.md).

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Apex's HTML is untouched. Text files never go through Apex. | Pass |
| II Viewer, not editor | Nothing is written in the folder; indented JSON exists only on the page. | Pass |
| III Core decides | Kind, language, table, limits, wording and what Show Source applies to are Core. The page script applies the coloring limit with numbers Core gives it. | Pass |
| IV Native Mac | Safari's name and shortcut for Show Source; the system spinner. | Pass |
| V No silent failures | Empty, broken, too big, not text, colors given up and a page that died each say so. | Pass |
| VI Tests ship with the code | A spec for each new Core file; more in the changed ones. | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/007-text-files/
├── spec.md, survey.md, research.md, plan.md, data-model.md, quickstart.md
├── contracts/core-api.md, contracts/page-script.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

New in [Core](../../Sources/ViewmasterCore):

| File | Job |
|---|---|
| `SourceLanguage.swift` | The language a file is highlighted as, from its extension, name or first line |
| `SourceFragment.swift` | Text as highlighted source for the page |
| `JSONLayout.swift` | One-line JSON spread out, its text otherwise untouched |
| `DelimitedText.swift` | A CSV's or TSV's rows and cells |
| `TableFragment.swift` | Rows as a table |
| `PictureFragment.swift` | An SVG as a picture |
| `HTMLText.swift` | Text made safe inside HTML, moved out of `PageBuilder` |
| `PageID.swift` | Which file a page shows, and whether it's the page or its source |
| `RenderLimits.swift` | How much is too much to color, lay out or show |

Changed in Core:

| File | Change |
|---|---|
| [FileKind.swift](../../Sources/ViewmasterCore/FileKind.swift) | More extensions, known names, plain text, pictures |
| [FolderItem.swift](../../Sources/ViewmasterCore/FolderItem.swift) | A symlink's kind is its target's, as `docs/spec.md` says |
| [FileFacts.swift](../../Sources/ViewmasterCore/FileFacts.swift) | `note` becomes `shown`: any file Viewmaster shows, scripts included |
| [FolderReader.swift](../../Sources/ViewmasterCore/FolderReader.swift) | Whether a file with no extension holds text; a size check before reading |
| [LinkTarget.swift](../../Sources/ViewmasterCore/LinkTarget.swift), [OpenDialogChoice.swift](../../Sources/ViewmasterCore/OpenDialogChoice.swift) | Follow `shown` |
| [SelectionPreview.swift](../../Sources/ViewmasterCore/SelectionPreview.swift) | Chooses the fragment for each kind, and page or source |
| [RenderedPage.swift](../../Sources/ViewmasterCore/RenderedPage.swift), [PaneContent.swift](../../Sources/ViewmasterCore/PaneContent.swift) | The page carries its `PageID`; new problems |
| [MarkdownRenderer.swift](../../Sources/ViewmasterCore/MarkdownRenderer.swift) | One note at a time |
| [SidebarSymbol.swift](../../Sources/ViewmasterCore/SidebarSymbol.swift) | Its own list first, so no icon changes by accident |
| [viewmaster.css](../../Sources/ViewmasterCore/Resources/Theme/viewmaster.css), [viewmaster.js](../../Sources/ViewmasterCore/Resources/Theme/viewmaster.js), [find.js](../../Sources/ViewmasterCore/Resources/Theme/find.js) | The look of source, tables and pictures; coloring; sideways |
| `color-worker.js`, in the same folder | New: colors text beside the page |

In the [app](../../Sources/ViewmasterApp):

| File | Change |
|---|---|
| `PaneLoader.swift` | New: asks Core for the pane off the main thread, drops stale answers, and says when he's waiting |
| `ShowSourceItem.swift` | New: View > Show Source |
| [FolderWindowModel.swift](../../Sources/ViewmasterApp/FolderWindowModel.swift) | Hands the pane to `PaneLoader`; page or source |
| [PageView.swift](../../Sources/ViewmasterApp/PageView.swift), [PaneView.swift](../../Sources/ViewmasterApp/PaneView.swift) | The page's own ID; the spinner; a new web view when he leaves a busy page; a page that died |
| [PageNavigator.swift](../../Sources/ViewmasterApp/PageNavigator.swift) | The source has no place on the trail |
| [Info.plist](../../Sources/ViewmasterApp/Info.plist) | Open With for text files, never as the default app |

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't change.
[ARCHITECTURE.md](../../ARCHITECTURE.md) gets the module table, the decisions in [research.md](research.md), and
its backlog item about the main thread removed, in the same work.

## How it fits together

- **Choosing a file** starts a numbered request. Core answers off the main thread, and an answer to an old request is
  dropped. The page being left stays until the new one is ready, or until the spinner covers it.
- **The page knows what it is.** Its `PageID` comes from Core with the page, never from the selection, so a late page
  can't be taken for another file's.
- **A live update** is the same request with the same ID: it changes in place, with no spinner.
- **An ordinary code file** is colored before it first shows, as code in notes is. A long one shows as plain text at
  once, with a small spinner in the corner until its colors arrive.
- **Leaving a page that's still busy** throws its web view away, so the next file never waits for it.
- **A code page or a table scrolls sideways as a whole**, so the scroll bar is always at the bottom of the window.
- **Show Source** asks for the same file under another `PageID`. Going anywhere else goes back to pages.

## Tests that matter most

- Every kind in the spec gets its language, and nothing with a known extension is opened to find out.
- A link to a script shows it; a link to a program or an app never opens it.
- HTML and script in a code file, a cell or an SVG come out as characters or do nothing.
- JSON spread out has the same characters outside its spaces and line breaks.
- Quoted commas, quotation marks and line breaks; rows of different lengths.
- Past each limit, the page is plain text and says why.

## Complexity Tracking

No violations.

## Open items for implement

- **The timings in [research.md](research.md)** are Claude's until Ken judges them live.
- **⌘+ while scrolled far right** may lose the line he's on. Checked in the walk-through.
- **Swapping colors in** must keep his place and Find's matches.
