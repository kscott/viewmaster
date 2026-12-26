# Tasks: Links between notes

**Input**: design documents in `specs/006-note-links/`

**Tests**: required (constitution VI). Each Core task writes its spec first, and both land in one commit.

**Format**: `[P]` can be done alongside its neighbors; `[US…]` is the user story in [spec.md](spec.md).

Built straight through; Ken reviews the finished feature live.

## Foundation

Everything else needs these.

- [X] T001 [P] `FileFacts` and `FolderReader.facts(at:)`: a folder, a note, something that would run, or another
  file, after following a symlink, spelled as the folder lists it. `Sources/ViewmasterCore/FileFacts.swift`,
  `FolderReader.swift`; `FileFactsSpec.swift`, `FolderReaderSpec.swift`
- [X] T002 [P] `RenderedPage` carries its file. `RenderedPage.swift`, `PageBuilder.swift`,
  `SelectionPreview.swift`, and their specs
- [X] T003 [P] `PageStart`: top, a place at a text size, or a heading. `PageStart.swift`, `PageStartSpec.swift`
- [X] T004 The page answers its place and starts where it's told, per
  [contracts/page-script.md](contracts/page-script.md). `Sources/ViewmasterCore/Resources/Theme/viewmaster.js`,
  `Sources/ViewmasterApp/PageView.swift`

## Follow a link to another note (US1, P1)

**Check**: links across subfolders, to a heading, to a folder and to a note outside all arrive.

- [X] T005 [US1] `LinkTarget`, replacing `LinkPolicy` and its spec. `LinkTarget.swift`, `LinkTargetSpec.swift`
- [X] T006 [US1] A selected note shows from disk before the sidebar has read its folders, hidden ones included.
  `SelectionPreview.swift`, `SelectionPreviewSpec.swift`
- [X] T007 [US1] `PageNavigator` does what a `LinkTarget` says, within the window; the page hands it every link,
  `file:` ones and right-click > Open Link included. `PageNavigator.swift`, `PageView.swift`,
  `FolderWindowModel.swift`
- [X] T008 [US1] A link outside the open folder opens a new window with the note showing.
  `AppDelegate.swift`, `FolderWindowController.swift`
- [X] T009 [US1] Two windows on one folder each come back as they were. `OpenFolders.swift`, `LaunchPlan.swift`,
  their specs, `AppDelegate.swift`

## Go back (US2, P2)

**Check**: Back and Forward return to the same line, by link, sidebar, heading and footnote.

- [X] T010 [P] [US2] `Trail`, with every rule in [data-model.md](data-model.md#trail). `Trail.swift`,
  `TrailSpec.swift`
- [X] T011 [US2] The navigator keeps the trail: asks the page for its place on leaving, and starts it there on
  going back. `PageNavigator.swift`, `FolderWindowModel.swift`, `SidebarOutlineController.swift`
- [X] T012 [US2] Go > Back (⌘[) and Forward (⌘]), and the arrows before the title, dimmed with nowhere to go.
  `TrailItems.swift`, `TrailToolbarItem.swift`, `ViewmasterApp.swift`, `FolderWindowController.swift`
- [X] T013 [US2] Measure the narrowest page column and window with the real arrows and find bar, and set them.
  `InitialWindowFrame.swift`, its spec, `FolderSplitViewController.swift`

## See where he is (US4, P2)

**Check**: the path is at the bottom, a double-click goes to a folder in it, and ⌘/ hides it.

- [X] T014 [P] [US4] `StatusLine`: the path, a link or a message. `StatusLine.swift`, `StatusLineSpec.swift`
- [X] T015 [P] [US4] The title is the name alone. `WindowTitle.swift`, `WindowTitleSpec.swift`
- [X] T016 [US4] The status bar below the page, with double-click, and View > Hide Status Bar (⌘/) for every
  window, remembered. `StatusBar.swift`, `PaneView.swift`, `ViewmasterApp.swift`

## Links to everything else (US3, P3)

**Check**: a PDF opens, a script and an app are shown in Finder, a missing file is named.

- [X] T017 [US3] Open in its app, show in Finder, and say what's missing or can't be opened.
  `PageNavigator.swift`
- [X] T018 [US3] Pointing at a link shows where it goes. `viewmaster.js`, `PageView.swift`, `StatusBar.swift`

## Finish

- [X] T019 `ARCHITECTURE.md`: the module table and decision log. `docs/spec.md`: anything the build settled.
- [X] T020 `./scripts/lint` and `./scripts/coverage`; report any fall in coverage.
- [X] T021 Walk every step of [quickstart.md](quickstart.md) in the built app, and check every link between notes
  in `~/Notes` by reading only (SC-002). Left to the live review: clicking the PDF, script and app links, which
  open other apps on Ken's Mac; light mode; full screen.
- [X] T022 Live review with Ken (SC-005), then merge. "links fine otherwise" (2026-12-25): the solid toolbar in
  full screen is #93.

## Order

- Foundation, then US1. US2 and US4 need US1's navigator, not each other. US3 needs US4's status bar.
- US1 alone is already useful: links work, with the sidebar as the way back.
