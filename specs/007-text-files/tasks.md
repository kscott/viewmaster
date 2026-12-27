# Tasks: Text files

**Input**: design documents in `specs/007-text-files/`

**Tests**: required (constitution VI). Each Core task writes its spec first, and both land in one commit.

**Format**: `[P]` can be done alongside its neighbors; `[US…]` is the user story in [spec.md](spec.md). Core files are in
`Sources/ViewmasterCore/`, app files in `Sources/ViewmasterApp/`, theme files in
`Sources/ViewmasterCore/Resources/Theme/`, specs in `Tests/ViewmasterCoreTests/`.

Built straight through; Ken reviews the finished feature live.

## Foundation

Everything else needs these.

- [X] T001 [P] `HTMLText`: escaping, moved out of `PageBuilder`. `HTMLText.swift`, `HTMLTextSpec.swift`,
  `PageBuilder.swift`
- [X] T002 [P] `SourceLanguage`: by name, and from a `#!` line. `SourceLanguage.swift`, `SourceLanguageSpec.swift`
- [X] T003 `FileKind`: every row of [data-model.md](data-model.md#filekind); the sidebar's icons unchanged; a symlink's
  kind is its target's. `FileKind.swift`, `SidebarSymbol.swift`, `FolderItem.swift`, and their specs
- [X] T004 [P] `PageID`, carried by `RenderedPage`, and used for loading, updating in place and the kept place.
  `PageID.swift`, `PageIDSpec.swift`, `RenderedPage.swift`, `PageBuilder.swift`, `SelectionPreview.swift`,
  `PageView.swift`, `PaneView.swift`, `FolderWindowModel.swift`, `PageNavigator.swift`
- [X] T005 [P] `RenderLimits`, with the numbers in [research.md](research.md). `RenderLimits.swift`,
  `RenderLimitsSpec.swift`
- [X] T006 Reading: the size checked first, whether a file is text, and the new problems in words.
  `FolderReader.swift`, `PaneContent.swift`, and their specs
- [X] T007 Apex renders one note at a time, and a cancelled one not at all. `MarkdownRenderer.swift`,
  `MarkdownRendererSpec.swift`
- [X] T008 The pane is read and rendered off the main thread; stale answers dropped; the spinner after half a second;
  a new web view when he leaves a busy page; a page that died says so. `PaneLoader.swift`,
  `FolderWindowModel.swift`, `PaneView.swift`, `PageView.swift`, `SelectionPreview.swift`

## Read code (US1, P1)

**Check**: every code, settings and script file in this project shows colored, with no box, like the notes.

- [X] T009 [P] [US1] `JSONLayout`: one line of valid JSON spread out. `JSONLayout.swift`, `JSONLayoutSpec.swift`
- [X] T010 [US1] `SourceFragment`, and `SelectionPreview` choosing it for code, plain text and files with no extension;
  a note past its limit too. `SourceFragment.swift`, `SourceFragmentSpec.swift`, `SelectionPreview.swift`,
  `SelectionPreviewSpec.swift`
- [X] T011 [US1] The look of source: 14 points, no box, long lines sideways with the right margin kept, plain text
  wrapped. `viewmaster.css`, `ThemeFilesSpec.swift`
- [X] T012 [US1] Coloring per [contracts/page-script.md](contracts/page-script.md): short files as they load, long ones
  in the worker, given up past the limit, with the small spinner meanwhile. `viewmaster.js`, `color-worker.js`,
  `ThemeFiles.swift`, `PageBuilder.swift`, `PageView.swift`

## Everything he can do in a note (US2, P2)

**Check**: Find, text size, Back, live update, links and Open… all work on a code file.

- [X] T013 [P] [US2] Find brings a match into view sideways. `find.js`
- [X] T014 [US2] `FileFacts.shown`: links and the Open dialog take every file Viewmaster shows; programs still go to
  Finder. `FileFacts.swift`, `FolderReader.swift`, `LinkTarget.swift`, `OpenDialogChoice.swift`, and their specs
- [X] T015 [US2] Open With for text files, as an alternate and never the default. `Info.plist`

## Read a table (US3, P3)

**Check**: a CSV looks like a table in a note, and its last column can be reached.

- [X] T016 [P] [US3] `DelimitedText`. `DelimitedText.swift`, `DelimitedTextSpec.swift`
- [X] T017 [US3] `TableFragment`, chosen for CSV and TSV, plain text past the limit; scrolls as a whole page.
  `TableFragment.swift`, `TableFragmentSpec.swift`, `SelectionPreview.swift`, `viewmaster.css`

## See the picture, or the source (US4, P3)

**Check**: the app icon shows as a picture; Show Source works on it and on a note.

- [X] T018 [P] [US4] `PictureFragment`: an SVG as an image, a broken one named with its line; text size dimmed.
  `PictureFragment.swift`, `PictureFragmentSpec.swift`, `SelectionPreview.swift`, `viewmaster.css`
- [X] T019 [US4] View > Show Source (⌥⌘U), until he goes to another file; back at the same place in the page.
  `ShowSourceItem.swift`, `ViewmasterApp.swift`, `FolderWindowModel.swift`, `PageNavigator.swift`

## Finish

- [X] T020 `ARCHITECTURE.md`: the module table, decision log and backlog. `docs/spec.md`: what this feature settled,
  and that a file opened in an existing window brings it to the front (already built).
- [X] T021 `./scripts/lint` and `./scripts/coverage`; report any fall in coverage.
- [X] T022 Walk every step of [quickstart.md](quickstart.md) in the built app. Left for the live review, since they
  take over the screen: the Open dialog, a link to a program (Finder comes forward), and full screen.
- [X] T023 Live review with Ken (SC-005), then merge.

## Order

- Foundation, then US1. US2, US3 and US4 need US1's fragment and look, not each other.
- US1 alone is already useful: a project's code can be read in Viewmaster.
