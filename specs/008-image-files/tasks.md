# Tasks: Image files

**Input**: design documents in `specs/008-image-files/`

**Tests**: required (constitution VI). Each Core task writes its spec first, and both land in one commit.

**Format**: `[P]` can be done alongside its neighbors; `[US…]` is the user story in [spec.md](spec.md). Core files are in
`Sources/ViewmasterCore/`, app files in `Sources/ViewmasterApp/`, theme files in
`Sources/ViewmasterCore/Resources/Theme/`, specs in `Tests/ViewmasterCoreTests/`.

Built straight through; Ken reviews the finished feature live.

## Foundation

Everything else needs these.

- [ ] T001 `FileKind`: `picture` says SVG or bitmap, by [data-model.md](data-model.md#filekind); "shown" apart from "made
  from its text"; `.icns` gets the picture icon. `FileKind.swift`, `SidebarSymbol.swift`, and their specs
- [ ] T002 [P] `PageAddress`: a version that comes off again, taken from when a file was saved and its size.
  `PageAddress.swift`, `FolderReader.swift`, and their specs
- [ ] T003 [P] `BitmapCheck`: whether an image can be drawn, or why not, in words. `BitmapCheck.swift`,
  `BitmapCheckSpec.swift`, `PictureFragment.swift`, `PictureFragmentSpec.swift`

## See an image (US1, P1)

**Check**: every image in `~/Notes` and this project shows, upright and fitted; a bad one says why.

- [ ] T004 [US1] `PageFile`: a file's bytes and type, an icon file's largest picture as PNG; the app serves what it
  answers. `PageFile.swift`, `PageFileSpec.swift`, `PageFileHandler.swift`
- [ ] T005 [US1] A bitmap's page: its own branch after the size check, loaded by the address of the file a link leads
  to. `PictureFragment.swift`, `FilePage.swift`, and their specs
- [ ] T006 [US1] Full size is one image pixel to one screen pixel, and shrinks to fit the window.
  `viewmaster.js`, `viewmaster.css`

## Light and dark (US2, P2)

**Check**: a drawing on a clear background can be read in dark mode; a photo shows no backing.

- [ ] T007 [US2] The backing in dark mode, for `.viewmaster-picture` only, with the grey and the cream ready to
  compare. `viewmaster.css`, `ThemeFilesSpec.swift`

## Look closer (US4, P2)

**Check**: ⌘0, ⌘+, ⌘− and ⌘9 on a photo, a tiny picture and an SVG; text size in a note is unchanged.

- [ ] T008 [P] [US4] `SizeStep`, moved out of `TextSize`, and `PictureZoom`, by
  [data-model.md](data-model.md#picturezoom). `SizeStep.swift`, `PictureZoom.swift`, `PictureZoomSpec.swift`,
  `TextSize.swift`, `TextSizeSpec.swift`
- [ ] T009 [US4] `RenderedPage` says what ⌘+ changes. `RenderedPage.swift`, `FilePage.swift`, and their specs
- [ ] T010 [US4] The zoom is remembered with the window, and cleared by another selection. `WindowState.swift`,
  `WindowStateSpec.swift`, `OpenFoldersSpec.swift`
- [ ] T011 [US4] The page draws the zoom, keeps the middle in the middle, and reports the percentage it's drawn at, per
  [contracts/page-script.md](contracts/page-script.md). `viewmaster.js`, `viewmaster.css`, `PageView.swift`,
  `PageScript.swift`
- [ ] T012 [US4] The View menu: one item for each shortcut, named for what it changes, and Zoom to Fit.
  `PageSizeItems.swift`, `ViewmasterApp.swift`, `FolderWindowModel.swift`, `FolderWindowModel+Size.swift`

## Everything else a page does (US3, P3)

**Check**: a link to a photo and back; a replaced image; Open… and Open With.

- [ ] T013 [US3] `FileFacts` goes by "shown", so links, File > Open… and handed-in files take images.
  `FileFacts.swift`, and the specs of `FileFacts`, `LinkTarget` and `OpenDialogChoice`
- [ ] T014 [US3] Back, Forward and a relaunch return a picture at its zoom and place, across as well as down.
  `PagePlace.swift`, `PageStart.swift`, `Trail.swift`, their specs, `PageNavigator.swift`, `PageScript.swift`,
  `viewmaster.js`
- [ ] T015 [US3] A saved change shows in place, at the same zoom. `FilePageSpec.swift`, `viewmaster.js`
- [ ] T016 [P] [US3] Open With for the covered types, as an alternate and never the default. `Info.plist`

## Finish

- [ ] T017 Time the largest photos several times in the built app against SC-002; if one is over, do what
  [research.md](research.md) says.
- [ ] T018 `ARCHITECTURE.md`: the module table and decision log. `docs/spec.md`: ⌘+ zooms a picture.
- [ ] T019 `./scripts/lint` and `./scripts/coverage`; report any fall in coverage.
- [ ] T020 Walk every step of [quickstart.md](quickstart.md) in the built app, leaving for the live review what would
  take over the screen.
- [ ] T021 Live review with Ken (SC-004), then merge.

## Order

- Foundation, then US1. US2, US3 and US4 need US1's picture on the page; T014 also needs US4's zoom.
- US1 alone is already useful: images can be seen in Viewmaster.
