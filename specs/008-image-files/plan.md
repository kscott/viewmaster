# Implementation Plan: Image files

**Branch**: `issue-115` | **Date**: 2026-12-27 | **Spec**: [spec.md](spec.md)

**Input**: [spec.md](spec.md), the survey in [survey.md](survey.md), and the trials in [research.md](research.md).

## Summary

An image file becomes a page the way an SVG does, but loaded by its address instead of held in the page. Core checks
that it can be drawn, turns an icon file into PNG as it's served, and decides the zoom. The page draws the picture at
that zoom and tells the app how large it came out.

## Technical Context

**Language/Version**: Swift 6, SwiftPM, Command Line Tools only; plain JavaScript and CSS in the page.

**Primary Dependencies**: none new. Core starts using ImageIO, which is part of macOS and isn't a UI framework.

**Storage**: the zoom, and how far across the page is, with what each window already remembers. State stored earlier
still reads.

**Testing**: Swift Testing for Core. Zoom in the page, the menus and the backing by live review, after Claude walks the
same steps in the built app.

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: a photo straight from a phone shows within a second (SC-002).

**Constraints**: Core imports no AppKit; nothing written to the viewed folder; `FolderWindowModel` is near its size
limit.

**Scale/Scope**: photos of 24 megapixels; files up to the 100 MB limit there is now.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Notes and the images in them don't change. | Pass |
| II Viewer, not editor | Nothing is written in the folder; an icon's PNG exists only in memory. | Pass |
| III Core decides | Kind, whether it can be drawn, zoom, steps, menu wording and what's dimmed are Core. The page only measures and draws. | Pass |
| IV Native Mac | Preview's commands and shortcuts; Retina and rotation as the Mac does them. | Pass |
| V No silent failures | Empty and undrawable files say so. A cut-short photo shows in part: the Mac can't tell it from a whole one. | Pass |
| VI Tests ship with the code | A spec for each new Core file; more in the changed ones. | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/008-image-files/
├── spec.md, survey.md, research.md, plan.md, data-model.md, quickstart.md
├── contracts/core-api.md, contracts/page-script.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

New in [Core](../../Sources/ViewmasterCore):

| File | Job |
|---|---|
| `PictureZoom.swift` | How large a picture is drawn, and the steps it moves in |
| `SizeStep.swift` | Bigger or smaller, for text and pictures |
| `BitmapCheck.swift` | Whether an image file can be drawn, or why not |
| `PageFile.swift` | What's served for an address: a file's bytes and type, an icon file's largest picture as PNG |

Changed in Core:

| File | Change |
|---|---|
| [FileKind.swift](../../Sources/ViewmasterCore/FileKind.swift) | Images; "shown" apart from "made from its text" |
| [FileFacts.swift](../../Sources/ViewmasterCore/FileFacts.swift) | Goes by "shown", so links, File > Open… and handed-in files follow |
| [FilePage.swift](../../Sources/ViewmasterCore/FilePage.swift) | Images leave the path for text after the size check |
| [PictureFragment.swift](../../Sources/ViewmasterCore/PictureFragment.swift) | The picture's markup, for both sorts |
| [PageAddress.swift](../../Sources/ViewmasterCore/PageAddress.swift), [FolderReader.swift](../../Sources/ViewmasterCore/FolderReader.swift) | An address that changes when the file does |
| [RenderedPage.swift](../../Sources/ViewmasterCore/RenderedPage.swift) | What ⌘+ changes, in place of whether there's text |
| [WindowState.swift](../../Sources/ViewmasterCore/WindowState.swift), [PagePlace.swift](../../Sources/ViewmasterCore/PagePlace.swift), [PageStart.swift](../../Sources/ViewmasterCore/PageStart.swift), [Trail.swift](../../Sources/ViewmasterCore/Trail.swift) | The zoom, and the place across |
| [SidebarSymbol.swift](../../Sources/ViewmasterCore/SidebarSymbol.swift) | The picture icon for `.icns` |
| [viewmaster.js](../../Sources/ViewmasterCore/Resources/Theme/viewmaster.js), [viewmaster.css](../../Sources/ViewmasterCore/Resources/Theme/viewmaster.css) | Zoom, full size on Retina, the backing |

In the [app](../../Sources/ViewmasterApp):

| File | Change |
|---|---|
| `PageSizeItems.swift` | `TextSizeItems` renamed: the same shortcuts, for text or a picture, and Zoom to Fit |
| `FolderWindowModel+Size.swift` | The text size and the zoom, moved out of the model's own file |
| [PageFileHandler.swift](../../Sources/ViewmasterApp/PageFileHandler.swift) | Serves what `PageFile` answers |
| [PageView.swift](../../Sources/ViewmasterApp/PageView.swift), [PageScript.swift](../../Sources/ViewmasterApp/PageScript.swift), [PageNavigator.swift](../../Sources/ViewmasterApp/PageNavigator.swift) | Pass the zoom and place to the page and back |
| [Info.plist](../../Sources/ViewmasterApp/Info.plist) | Open With for the covered types, never as the default |

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't change.
[ARCHITECTURE.md](../../ARCHITECTURE.md) gets the module table and the decisions in [research.md](research.md), and
[docs/spec.md](../../docs/spec.md) says ⌘+ zooms a picture, in the same work.

## How it fits together

- **Choosing an image** goes the way any file does: Core works off the main thread, with the spinner when it's slow.
- **Its address holds a version**, from the time it was saved and its size. A saved change is a new address, so the
  page updates in place and keeps the zoom.
- **Every picture opens** at its own size, or shrunk to fit. An SVG still opens as it does today.
- **⌘+ and ⌘−** step from the size the picture is drawn at, which the page reports. They stop at 100 percent on the way
  past.
- **The View menu names what it does**: Make Text Bigger on a note is Zoom In on a picture. One item for each
  shortcut, so two never compete for it.
- **Going back to a picture** restores its zoom and place. A note still goes back to its normal text size.
- **The backing** is a color behind the picture, in dark mode. Photos cover it, so nothing is detected.

## Tests that matter most

- Every image type is shown; raw, Photoshop and PDF files still aren't.
- Text named `.png` and an empty file each say what's wrong.
- A saved change gives a different page.
- A name with `?`, `#` or `%` still loads.
- Zoom steps from an odd size, both ends, and stopping at 100.
- Windows remembered before this feature all come back.

## Complexity Tracking

No violations.

## Open items for implement

- **The largest JPEG took about 1.2 seconds** in one trial run, over the one-second goal. Measured again in the built
  app; what to do if it holds is in [research.md](research.md).
- **Grey or cream** for the backing is Ken's, in the live review.
