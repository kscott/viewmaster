# Implementation Plan: HTML files

**Branch**: `issue-112` | **Date**: 2026-12-30 | **Spec**: [spec.md](spec.md)

**Input**: [spec.md](spec.md), the survey in [survey.md](survey.md), and the trials in [research.md](research.md).

## Summary

An HTML file opens at its own address, the way Safari opens one, in a web view made for it. WebKit's own rules let it
load anything and read nothing. Viewmaster's scripts for find, links and the place run where the page can't see them.
Core decides where a page may go and when it's loaded again.

## Technical Context

**Language/Version**: Swift 6, SwiftPM; plain JavaScript and CSS in the page.

**Primary Dependencies**: none new.

**Storage**: the page's zoom, with what each window already remembers. What a page saves for itself is kept in memory
only.

**Testing**: Swift Testing. Hostile pages are loaded for real, each with a control that has the protection off.

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: a mockup shows within a second (SC-003), whatever the web is still sending.

**Constraints**: Core imports no AppKit; nothing written to the viewed folder; `PageView.swift` and
`FolderWindowModel.swift` are near the size limit, so new work goes in new files.

**Scale/Scope**: files up to the 100 MB limit there is now.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Notes render as before. HTML files keep their own look, as Ken settled. | Pass |
| II Viewer, not editor | Nothing is written in the folder. | Pass |
| III Core decides | Kind, what takes a load, where a page may go, zoom and the landing page are Core. | Pass |
| IV Native Mac | WebKit's own handling of local files, zoom and dark mode; standard message boxes. | Pass |
| V No silent failures | A page that can't load, is empty or stops says so by name. | Pass |
| VI Tests ship with the code | A spec for each new file. No network: a second local server stands in for the web. | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/011-html-files/
├── spec.md, survey.md, research.md, plan.md, data-model.md, quickstart.md
├── contracts/core-api.md, contracts/page-script.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

New in [Core](../../Sources/ViewmasterCore):

| File | Job |
|---|---|
| `PageContents.swift` | What a page is made of, and what it takes to go from one to the next |
| `PageMove.swift`, `PageAction.swift` | Whether a page may go where it's going, and whether that's his doing |
| `AddedScript.swift` | The script Viewmaster adds beside an HTML file |
| `MarkupText.swift` | An HTML file's source, in older text encodings too |
| `Resources/Theme/page.js` | What Viewmaster needs from any page: the place, links, clicks, the tint |
| `Resources/Theme/find.css`, `tint.css` | Find's highlight colors; the tint |

Changed in Core:

| File | Change |
|---|---|
| [FileKind.swift](../../Sources/ViewmasterCore/FileKind.swift), [SidebarSymbol.swift](../../Sources/ViewmasterCore/SidebarSymbol.swift) | Web pages; the icon for `.htm` and `.xhtml` |
| [FilePage.swift](../../Sources/ViewmasterCore/FilePage.swift), [RenderedPage.swift](../../Sources/ViewmasterCore/RenderedPage.swift), [PageBuilder.swift](../../Sources/ViewmasterCore/PageBuilder.swift) | A page that is a file |
| [FolderLanding.swift](../../Sources/ViewmasterCore/FolderLanding.swift), [SelectionPreview.swift](../../Sources/ViewmasterCore/SelectionPreview.swift) | `index.html` as a folder's page, with its kind |
| [SizeCommand.swift](../../Sources/ViewmasterCore/SizeCommand.swift), [WindowState.swift](../../Sources/ViewmasterCore/WindowState.swift), [Trail.swift](../../Sources/ViewmasterCore/Trail.swift) | Whole-page zoom |
| [StatusLine.swift](../../Sources/ViewmasterCore/StatusLine.swift) | `#heading` links on a page at its own address |
| [ThemeFiles.swift](../../Sources/ViewmasterCore/ThemeFiles.swift) | The new theme files |
| [viewmaster.js](../../Sources/ViewmasterCore/Resources/Theme/viewmaster.js), [find.js](../../Sources/ViewmasterCore/Resources/Theme/find.js) | Split; find notices a page changing itself |

New in the [app](../../Sources/ViewmasterApp):

| File | Job |
|---|---|
| `WebViewSetup.swift` | The web view each kind of page gets |
| `PageCoordinator.swift`, `PageMessage.swift` | Moved out of `PageView.swift`: loading pages, and what they report |
| `PageDialogs.swift` | A page's message boxes, and refusing the camera, microphone and new windows |

Changed in the app:

| File | Change |
|---|---|
| [PageView.swift](../../Sources/ViewmasterApp/PageView.swift), [PageScript.swift](../../Sources/ViewmasterApp/PageScript.swift) | Ask Core about loads and moves; name the script world in one place |
| [PaneLoader.swift](../../Sources/ViewmasterApp/PaneLoader.swift) | A new web view going to or from an HTML page |
| [Info.plist](../../Sources/ViewmasterApp/Info.plist) | Open With for HTML, never as the default; plain `http:` in pages |

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't change.
[ARCHITECTURE.md](../../ARCHITECTURE.md) gets the module table and the decisions in [research.md](research.md), in the
same work.

## How it fits together

- **Clicking an HTML file** checks it's there, not empty and not too big, then hands its address to WebKit.
- **It shows as soon as its own content is in.** Pictures still coming from the web fill in, as in a browser.
- **A click on a link** goes by the rules a note's link does. A page that moves by itself stays where it is.
- **A form** counts as a link just after his click when it only asks for a page; one that sends data is refused.
- **Going to or from an HTML page** takes a new web view, so a stuck page can't hold up the next file.
- **A page that stops** is loaded again once. If it stops again, the window says so.
- **A saved change** loads the page again at the same place.
- **Message boxes** show on the page's own window. From the second one on, he can stop them for that page.
- **What a page saves for itself** is in memory, shared by HTML pages as in Safari, and gone when Viewmaster quits.

## Tests that matter most

- Every attack in [research.md](research.md), against the app's own web view, with its control.
- A page can't see or send Viewmaster's messages.
- A script's click, a refresh, a form and a new address all leave the window where it was; his click doesn't.
- Pictures, styles, fonts and scripts load from beside the page, above it and the stand-in web.
- A picture from the web that never arrives doesn't hold the page up.
- The tint: only in dark mode, never over a page's own colors.
- Windows remembered before this feature all come back.

## Complexity Tracking

No violations.

## Open items for implement

- **macOS 26**: GitHub's Mac runs it, so the same tests cover it there. Refusing a location request on it is unproven.
- **Another drive, and plain `http:`**, in the built app.
- **Captions**: the trial's control was blocked too, so the attack needs a file that would have worked.
- **Coverage**: scripts in our own world have to be counted there as well.
- **#142**, the find bar keeping an old search, is in code this touches; look for the cause while there.
