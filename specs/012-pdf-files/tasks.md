# Tasks: PDF files

**Input**: design documents in `specs/012-pdf-files/`

**Tests**: required (constitution VI). Each task writes its specs with its code, and both land in one commit. A new
app test is run once against its behavior broken on purpose, and has to fail.

**Format**: `[P]` can be done alongside its neighbors; `[US…]` is the user story in [spec.md](spec.md). Core files are in
`Sources/ViewmasterCore/`, app files in `Sources/ViewmasterApp/`, specs in `Tests/ViewmasterCoreTests/` and
`Tests/ViewmasterAppTests/`.

Built straight through; Ken reviews the finished feature live.

## Foundation

The window stops assuming a web page. Nothing new to see, and every test there is still passes.

- [x] T001 `PictureZoom` is renamed `Zoom`, stored as it was: [data-model.md](data-model.md) `Zoom`. `Zoom.swift`,
  everything that names it, and `ZoomSpec.swift`
- [x] T002 What draws a page, in place of `isFile`. `PageDrawing.swift`, `RenderedPage.swift`, `PaneLoader.swift`,
  `PageCoordinator.swift`, `PageView.swift`, and their specs
- [x] T003 The place is a position: [data-model.md](data-model.md) `PDFPlace.page`, `PagePosition` and
  `PagePlace.page`; places stored before still read. `PDFPlace.swift`, `PagePosition.swift`, `PagePlace.swift`,
  `PageStart.swift`, `Trail.swift`, `PageNavigator.swift`, and their specs
- [x] T004 The window talks to a `ShownPage`, by [contracts/core-api.md](contracts/core-api.md). `ShownPage.swift`,
  `ShownWebPage.swift`, `PageNavigator.swift`, `PageFinder.swift`, `FindBarController.swift`, and their specs;
  `PageScript.swift` and `FindScript.swift` go
- [x] T005 `FolderWindowModel+Size.swift` moves out of `FolderWindowModel.swift`, to make room

## Read a PDF (US1, P1)

**Check**: click through PDFs of one page and of many.

- [x] T006 [P] [US1] What a PDF's bytes are: damaged, locked or readable. `PDFFile.swift`, `PDFFileSpec.swift`, and
  `SamplePDF.swift` to make PDFs in tests
- [x] T007 [US1] A PDF is a kind that shows, and a page made of its bytes: [data-model.md](data-model.md)
  `PageContents.pdf` (FR-001, FR-014, FR-015). `FileKind.swift`, `FilePage.swift`, `PageContents.swift`, and the specs
  that used a PDF as what isn't shown
- [x] T008 [P] [US1] The pale tint as a color, held to the stylesheets' (FR-004). `Theme.swift`, `ThemeSpec.swift`
- [x] T009 [US1] The viewer in the pane: one page after another, filling the width, under the bars, tinted in the
  dark, text that can be copied unless the PDF forbids it, forms read-only (FR-001 to FR-004, FR-017).
  `GuardedPDFView.swift`, `TintedPDFDocument.swift`, `PDFPageView.swift`, `PDFCoordinator.swift`, `PaneView.swift`, `PaneLoader.swift`, and their
  specs
- [x] T010 [P] [US1] Open With for PDFs, never the default (FR-011). `Info.plist`

## Find and zoom (US2, P1)

**Check**: ⌘F, ⌘G, ⌘+, ⌘−, ⌘0, ⌘9, the magnifying glasses and a pinch.

- [x] T011 [P] [US2] Matches in plain text by find's rules, never over two pages (FR-005). `TextMatch.swift`,
  `FindPattern.swift`, and their specs
- [x] T012 [US2] Find in a PDF, off the main thread, with the bar's count and highlights (FR-005, FR-016).
  `PDFSearch.swift`, `ShownPDF.swift`, and their specs
- [x] T013 [US2] The size items, the printed size, and a pinch as the same zoom (FR-006, FR-007). `PageSizing.swift`,
  `SizeCommand.swift`, `PrintSize.swift`, `FolderWindowModel+Size.swift`, `PDFCoordinator.swift`, and their specs

## Get around by page (US3, P2)

**Check**: show the thumbnails, click one, scroll, relaunch.

- [x] T014 [US3] The strip, its View menu item and its memory: [data-model.md](data-model.md)
  `WindowState.showsThumbnails` (FR-008, FR-009). `WindowState.swift`, `PDFPane.swift`, `ThumbnailsItem.swift`,
  `FolderWindowModel.swift`, and their specs

## Everything else a page does (US4, P2)

**Check**: a link from a note, ⌘[ and ⌘], links inside, then save the file again.

- [x] T015 [US4] Clicks, links to a page, and what the status bar says (FR-010, FR-013). `PDFClick.swift`,
  `StatusLine.swift`, `GuardedPDFView.swift`, and their specs
- [x] T016 [US4] His place, on Back, on a relaunch and after a save (FR-007, FR-011). `ShownPDF.swift`,
  `PDFCoordinator.swift`, and their specs
- [x] T017 [US4] A good version stays while the next can't be read (FR-015). `LastGoodPage.swift`,
  `FolderWindowModel.swift`, and their specs
- [x] T018 [US4] Passwords: [data-model.md](data-model.md) `PaneContent.locked` and `PDFPasswords` (FR-012).
  `PaneContent.swift`, `PDFPasswords.swift`, `PasswordView.swift`, and their specs
- [x] T019 [US4] Hostile PDFs: a script, a program, Print, a form (FR-013, FR-017, SC-004). `HostilePDFSpec.swift`

## Finish

- [x] T020 [P] The module table and decision log in `ARCHITECTURE.md`; `docs/spec.md` is up to date
- [ ] T021 `./scripts/lint` and `./scripts/coverage`; then walk [quickstart.md](quickstart.md) in the built app
- [ ] T022 Live review with Ken (SC-005), then merge

## Order

The foundation first, in order. Then US1, since the rest needs the viewer. T011 and T014 stand alone; T013 and T012 can
go either way; T019 after T015. US1 alone already saves opening Preview.
