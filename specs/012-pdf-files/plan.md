# Implementation Plan: PDF files

**Branch**: `issue-58` | **Date**: 2027-01-01 | **Spec**: [spec.md](spec.md)

**Input**: [spec.md](spec.md), the survey in [survey.md](survey.md), and the trials in [research.md](research.md).

## Summary

A PDF shows in the Mac's own PDF viewer, in the same pane a note does. The window's find, zoom, Back and Forward, and
links stop assuming a web page and talk to whatever is showing. Core checks the file, matches the search, and decides
where a click leads; the viewer draws.

## Technical Context

**Language/Version**: Swift 6, SwiftPM.

**Primary Dependencies**: none added. PDFKit, in the app only, and CoreGraphics, in Core, come with macOS.

**Storage**: whether thumbnails show, and a page number in the place, with what each window already remembers.
Passwords are in memory only.

**Testing**: Swift Testing, with PDFs made in code. The hostile ones are opened for real and clicked.

**Target Platform**: macOS 27, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: the first page of a hundred within a second (SC-002).

**Constraints**: Core imports no AppKit, so no PDFKit; nothing written to the viewed folder; searching never on the
main thread; `FolderWindowModel.swift`, `PageFinder.swift` and `PageCoordinator.swift` are near the size limit.

**Scale/Scope**: files up to the 100 MB limit there is now.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Notes render as before. A PDF keeps its own look, but for the tint Ken chose. | Pass |
| II Viewer, not editor | Nothing is written. Forms are read-only. | Pass |
| III Core decides | Damaged or locked, matches, links, zoom, places, and how long a good page stays are Core. | Pass |
| IV Native Mac | The Mac's own viewer and thumbnails, its pinch, and Preview's shortcut for thumbnails. | Pass |
| V No silent failures | Damaged, empty, too big and locked each say so by name. A good version stays 3 seconds at most. | Pass |
| VI Tests ship with the code | A spec for each new file. No network, no PDF of Ken's. | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/012-pdf-files/
├── spec.md, survey.md, research.md, plan.md, data-model.md, quickstart.md
├── contracts/core-api.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

New in [Core](../../Sources/ViewmasterCore):

| File | Job |
|---|---|
| `PageDrawing.swift` | What draws a page: our document, an HTML file, or the PDF viewer |
| `PDFFile.swift` | Whether a PDF's bytes are damaged, locked or readable |
| `PDFPlace.swift`, `PagePosition.swift` | A point on a page of a PDF, and where he is in any page |
| `TextMatch.swift` | Where a search matches in a PDF's text |
| `PDFClick.swift` | What a click in a PDF leads to |
| `LastGoodPage.swift` | How long a page stays when its file can't be read any more |
| `PrintSize.swift` | How large a printed point is on a screen |

Changed in Core:

| File | Change |
|---|---|
| [FileKind.swift](../../Sources/ViewmasterCore/FileKind.swift), [FilePage.swift](../../Sources/ViewmasterCore/FilePage.swift), [PageContents.swift](../../Sources/ViewmasterCore/PageContents.swift), [RenderedPage.swift](../../Sources/ViewmasterCore/RenderedPage.swift), [PaneContent.swift](../../Sources/ViewmasterCore/PaneContent.swift) | A PDF is shown, or asks for its password |
| [PictureZoom.swift](../../Sources/ViewmasterCore/PictureZoom.swift) | Renamed `Zoom.swift`: pictures and PDFs |
| [SizeCommand.swift](../../Sources/ViewmasterCore/SizeCommand.swift), [PageSizing.swift](../../Sources/ViewmasterCore/PageSizing.swift) | The size items on a PDF |
| [PagePlace.swift](../../Sources/ViewmasterCore/PagePlace.swift), [PageStart.swift](../../Sources/ViewmasterCore/PageStart.swift), [Trail.swift](../../Sources/ViewmasterCore/Trail.swift), [WindowState.swift](../../Sources/ViewmasterCore/WindowState.swift) | Places in a PDF; the thumbnails choice |
| [FindPattern.swift](../../Sources/ViewmasterCore/FindPattern.swift), [StatusLine.swift](../../Sources/ViewmasterCore/StatusLine.swift), [Theme.swift](../../Sources/ViewmasterCore/Theme.swift) | Matching plain text; "Page 12"; the tint as a color |

New in the [app](../../Sources/ViewmasterApp):

| File | Job |
|---|---|
| `ShownPage.swift` | What the window asks of the page on screen |
| `ShownWebPage.swift` | A web page's answers, from `PageScript.swift` and `FindScript.swift`, which go |
| `ShownPDF.swift` | A PDF's answers |
| `PDFPageView.swift`, `PDFCoordinator.swift` | The PDF viewer in the pane, and what it reports |
| `TintedPDFView.swift` | The viewer itself: the tint, the gate for clicks, and pointing at a link |
| `PDFSearch.swift` | Reads a PDF's text and searches it, off the main thread |
| `PDFThumbnails.swift`, `ThumbnailsItem.swift` | The strip, and its View menu item |
| `PasswordView.swift`, `PDFPasswords.swift` | Asking for a password, and remembering it until he quits |
| `FolderWindowSize.swift` | Moved out of `FolderWindowModel.swift`, to make room |

Changed in the app:

| File | Change |
|---|---|
| [PageNavigator.swift](../../Sources/ViewmasterApp/PageNavigator.swift), [PageFinder.swift](../../Sources/ViewmasterApp/PageFinder.swift), [FindBarController.swift](../../Sources/ViewmasterApp/FindBarController.swift) | Talk to a `ShownPage`, not a web view |
| [PaneView.swift](../../Sources/ViewmasterApp/PaneView.swift), [PaneLoader.swift](../../Sources/ViewmasterApp/PaneLoader.swift), [PageView.swift](../../Sources/ViewmasterApp/PageView.swift), [PageCoordinator.swift](../../Sources/ViewmasterApp/PageCoordinator.swift) | Which view a page gets |
| [FolderWindowModel.swift](../../Sources/ViewmasterApp/FolderWindowModel.swift) | Passwords, the last good version, a zoom he made by pinching |
| [Info.plist](../../Sources/ViewmasterApp/Info.plist) | Open With for PDFs, never as the default |

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't change.
[ARCHITECTURE.md](../../ARCHITECTURE.md) gets the module table and the decisions in [research.md](research.md), in the
same work.

## Order

The window stops assuming a web page first, with nothing new to see and every test still passing. PDFs come after, on
top of that.

## How it fits together

- **Clicking a PDF** reads the whole file in the background and checks it. Then the viewer opens it from memory.
- **Find** reads the PDF's text once, in the background, and matches it by the rules a note's search has.
- **A pinch** changes the same zoom the menu does, so ⌘−, ⌘9 and Back all know about it.
- **A click on a link** becomes an address and goes by the rules a note's link does. A script, a program or a Print
  button goes nowhere.
- **The thumbnails** are a strip inside the pane. View > Show Thumbnails (⌥⌘2, Preview's shortcut).
- **Going to or from a PDF** takes a new view, as an HTML page does.
- **Saving the file again** opens the new version at the same page and point.

## Tests that matter most

- A PDF with a script, a program to run, a Print button and a form: nothing happens, whatever is clicked or opened.
- The file is the same, byte for byte, after everything he can do to it.
- Find: both kinds of quotation mark, a phrase over two lines, never over two pages, Full Word and Starts With.
- The page still fills the width after a resize, and keeps his size after a pinch.
- His place comes back after Back, after a relaunch at another window width, and in a shorter version.
- A password is never in what the windows store.
- Windows remembered before this feature all come back.

## Complexity Tracking

No violations.

## Open items for implement

- **The bars** over a PDF inside the app's own pane, and their color.
- **A script set to run on opening**: proved by a hostile PDF.
- **The right-click menu**: what PDFKit puts there, and what stays.
- **VoiceOver** reads a PDF through the viewer itself; check it, and name the thumbnails.
- **The tint's two copies** in the stylesheets are held to the new color by a test.
