# Implementation Plan: Text size

**Branch**: `issue-72` | **Date**: 2026-12-25 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/005-text-size/spec.md`; survey in
[survey.md](survey.md); a throwaway trial build, results in [research.md](research.md).

## Summary

The View menu gets Actual Size, Make Text Bigger and Make Text Smaller. Core holds the steps and
limits, and remembers the size with the window, beside the place in the page; changing the selection
clears both. The page's script changes the page's base font size, which scales all of the theme's
text and no images, and keeps what Ken was reading on screen.

## Technical Context

**Language/Version**: Swift 6, SwiftPM, Command Line Tools only; plain JavaScript and CSS in the page.

**Primary Dependencies**: none new.

**Storage**: one more optional value in the window state already kept in the app's settings.

**Testing**: Swift Testing for Core, including a check of the bundled CSS. The menu, page script and
page view by live review, after Claude walks the same steps in the built app.

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: a press shows within 100 ms on a page of a million characters (SC-004). The
trial took about 33.

**Constraints**: Core imports no AppKit; nothing written to the viewed folder; `github.css` stays an
unmodified copy; no `@State`.

**Scale/Scope**: one size per window, three menu items.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Apex's HTML is untouched; only the page's style changes. | Pass |
| II Viewer, not editor | The size is kept in the app's settings (FR-008). | Pass |
| III Core decides | Steps, limits, what can move, and when the size is cleared are Core. The clearing rule moves there from the app. The script only sets a size and holds the place. | Pass |
| IV Native Mac | Safari's names and the standard shortcuts; items dim, never go missing. | Pass |
| V No silent failures | A stored size that can't be read becomes the normal size, and never costs the remembered windows. | Pass |
| VI Tests ship with the code | A spec for the new Core file; more in the changed ones. | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | Each new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/005-text-size/
├── spec.md, survey.md, research.md, plan.md, data-model.md, quickstart.md
├── contracts/core-api.md, contracts/page-script.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

```text
Sources/ViewmasterCore/
├── TextSize.swift           new: the steps, the limits, and moving between them
├── WindowState.swift        + the size; changing the selection clears the place and the size
└── Resources/Theme/
    ├── viewmaster.js        + sets the size and holds the place
    ├── find.js              + the current match, if it's on screen
    └── viewmaster.css       + the base size, fixed side margins, long words wrap
Sources/ViewmasterApp/
├── TextSizeItems.swift      new: the three View menu items
├── FolderWindowModel.swift  + changes the size; loses its own clearing rule
├── FolderSplitViewController.swift, PaneView.swift   + pass the size to the page
├── PageView.swift           + applies the size
└── ViewmasterApp.swift      + the items, in the View menu
Tests/ViewmasterCoreTests/
├── TextSizeSpec             (new)
└── WindowStateSpec, OpenFoldersSpec, ThemeFilesSpec   (changed)
```

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't
change. In the same work, `ARCHITECTURE.md` gets the module table and a decision log entry: the size
is the page's base font size, so every theme has to size its text relative to it (#35, #61).

## How the app applies it

- **A change of size alone** reaches `PageCoordinator.show` with the same page, which today does
  nothing. It has to compare the size as well.
- **A page being loaded** gets the latest size when it finishes: size, then place, then shown. That
  covers a relaunch, and a reload after a failed update. A press while a note loads never touches the
  page being left.
- **The size and the place are stored together.** The script answers with the new offset, so quitting
  straight after a press can't pair the new size with the old place.
- **The menu asks the window's model,** not the web view, so PDFs (#58) can answer the same items
  later.

## Tests that matter most

- Windows stored before sizes existed still come back, and so do windows with an unreadable size.
- Each way of changing the selection clears the place and the size; the same selection again doesn't.
- A size between steps takes the nearest; both ends hold.
- No bundled stylesheet sets a fixed text size outside print. The whole design rests on that.

## Complexity Tracking

None.

## Open items for implement

- **The lost place** (research, "The exception"): seen in one series, never repeated, cause unknown.
  The recheck stays, and the walk-through before Ken's review repeats the changes near the top of a
  long note.
- **The steps and both ends,** and whether the size should be kept: Ken's live review.
- **For `ARCHITECTURE.md`'s backlog:** the page is called from two places in two styles (`FindScript`
  and `PageCoordinator`). Worth one shared caller; not needed here.
