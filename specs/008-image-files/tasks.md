# Tasks: Image files

**Input**: design documents in `specs/008-image-files/`

**Tests**: required (constitution VI). Each Core task writes its spec first, and both land in one commit.

**Format**: `[P]` can be done alongside its neighbors; `[US…]` is the user story in [spec.md](spec.md). Core files are in
`Sources/ViewmasterCore/`, app files in `Sources/ViewmasterApp/`, theme files in
`Sources/ViewmasterCore/Resources/Theme/`, specs in `Tests/ViewmasterCoreTests/`.

Built straight through; Ken reviews the finished feature live.

## Foundation

Everything else needs these.

- [X] T001 `FileKind`: `picture` says SVG or bitmap, by [data-model.md](data-model.md#filekind); "shown" apart from "made
  from its text"; `.icns` gets the picture icon. `FileKind.swift`, `SidebarSymbol.swift`, and their specs
- [X] T002 [P] `PageAddress`: a version that comes off again, taken from when a file was saved and its size.
  `PageAddress.swift`, `FolderReader.swift`, and their specs
- [X] T003 [P] `Bitmap` (planned as `BitmapCheck`): whether an image can be drawn, or why not, in words.
  `Bitmap.swift`, `BitmapSpec.swift`, `PictureFragment.swift`, `PictureFragmentSpec.swift`

## See an image (US1, P1)

**Check**: every image in `~/Notes` and this project shows, upright and fitted; a bad one says why.

- [X] T004 [US1] `PageFile`: a file's bytes and type, an icon file's largest picture as PNG; the app serves what it
  answers. `PageFile.swift`, `PageFileSpec.swift`, `PageFileHandler.swift`
- [X] T005 [US1] A bitmap's page: its own branch after the size check, loaded by the address of the file a link leads
  to. `PictureFragment.swift`, `FilePage.swift`, and their specs
- [X] T006 [US1] Full size is one image pixel to one screen pixel, and shrinks to fit the window.
  `viewmaster.js`, `viewmaster.css`

## Light and dark (US2, P2)

**Check**: a drawing on a clear background can be read in dark mode; a photo shows no backing.

- [X] T007 [US2] The backing in dark mode, for `.viewmaster-picture` only, with the grey and the cream ready to
  compare. `viewmaster.css`

## Look closer (US4, P2)

**Check**: ⌘0, ⌘+, ⌘− and ⌘9 on a photo, a tiny picture and an SVG; text size in a note is unchanged.

- [X] T008 [P] [US4] `SizeStep`, moved out of `TextSize`, and `PictureZoom`, by
  [data-model.md](data-model.md#picturezoom). `SizeStep.swift`, `PictureZoom.swift`, `PictureZoomSpec.swift`,
  `TextSize.swift`
- [X] T009 [US4] `RenderedPage` says what ⌘+ changes. `RenderedPage.swift`, `PageSizing.swift`, `FilePage.swift`,
  `FilePageSpec.swift`
- [X] T010 [US4] The zoom is remembered with the window, and cleared by another selection. `WindowState.swift`,
  `WindowStateSpec.swift`
- [X] T011 [US4] The page draws the zoom, keeps the middle in the middle, and reports the percentage it's drawn at, per
  [contracts/page-script.md](contracts/page-script.md). `viewmaster.js`, `viewmaster.css`, `PageView.swift`,
  `PageScript.swift`
- [X] T012 [US4] The View menu: one item for each shortcut, named for what it changes, and Zoom to Fit. What each does
  is Core's. `SizeCommand.swift`, `SizeCommandSpec.swift`, `PageSizeItems.swift`, `ViewmasterApp.swift`,
  `FolderWindowModel.swift`

## Everything else a page does (US3, P3)

**Check**: a link to a photo and back; a replaced image; Open… and Open With.

- [X] T013 [US3] `FileFacts` goes by "shown", so links, File > Open… and handed-in files take images.
  `FileFacts.swift`, and the specs of `FileFacts` and `OpenDialogChoice`
- [X] T014 [US3] Back, Forward and a relaunch return a picture at its zoom and place, across as well as down.
  `PageOffset.swift`, `PagePlace.swift`, `PageStart.swift`, `Trail.swift`, their specs, `PageNavigator.swift`,
  `PageScript.swift`, `viewmaster.js`
- [X] T015 [US3] A saved change shows in place, at the same zoom. `FilePageSpec.swift`, `viewmaster.js`
- [X] T016 [P] [US3] Open With for the covered types, as an alternate and never the default. `Info.plist`

## Finish

- [X] T017 Time the largest photos several times against SC-002: large JPEGs were over, so they're served as TIFF
  ([research.md](research.md)).
- [X] T018 `ARCHITECTURE.md`: the module table and decision log. `docs/spec.md`: ⌘+ zooms a picture.
- [X] T019 `./scripts/lint` and `./scripts/coverage`; report any fall in coverage.
- [X] T020 Check the pages out of sight, every image in `~/Notes` and this project included; what needs key presses in
  the app was left for the live review.
- [X] T021 Live review with Ken (SC-004), then merge. Ken, 2026-12-27: "images build looks ok".

## Order

- Foundation, then US1. US2, US3 and US4 need US1's picture on the page; T014 also needs US4's zoom.
- US1 alone is already useful: images can be seen in Viewmaster.
