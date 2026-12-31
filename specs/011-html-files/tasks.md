# Tasks: HTML files

**Input**: design documents in `specs/011-html-files/`

**Tests**: required (constitution VI). Each task writes its specs with its code, and both land in one commit. A new
app test is run once against its behavior broken on purpose, and has to fail.

**Format**: `[P]` can be done alongside its neighbors; `[US…]` is the user story in [spec.md](spec.md). Core files are in
`Sources/ViewmasterCore/`, app files in `Sources/ViewmasterApp/`, specs in `Tests/ViewmasterCoreTests/` and
`Tests/ViewmasterAppTests/`.

Built straight through; Ken reviews the finished feature live. Window tests run on his screen only when he says so.

## Foundation

Everything else needs these.

- [ ] T001 What a page is made of, and what it takes to go from one to the next, by
  [data-model.md](data-model.md#pagecontents-new-core). Every page there is now is `built`. `PageContents.swift`,
  `RenderedPage.swift`, `PageBuilder.swift`, `PageView.swift`, and their specs
- [ ] T002 [P] Whether a page may go where it's going, by [data-model.md](data-model.md#pagemove-new-core) (FR-006).
  `PageMove.swift`, `PageMoveSpec.swift`
- [ ] T003 `page.js` split from `viewmaster.js`, and find's colors in `find.css`, by
  [contracts/page-script.md](contracts/page-script.md); notes, code and pictures act as before.
  `Resources/Theme/`, `ThemeFiles.swift`, `PageBuilder.swift`, `scripts/page-coverage/scripts.mjs`, and their specs

## See the page (US1, P1)

**Check**: click through `docs/mockups/` and use the buttons.

- [ ] T004 [US1] HTML files are a kind that shows, with their icon; links, the Open dialog and handed-in files follow
  (FR-001, FR-012). `FileKind.swift`, `SidebarSymbol.swift`, and the specs of those, `FileFacts`, `OpenDialogChoice` and
  `LinkTarget`
- [ ] T005 [US1] The page is the file: checked for being there, empty or too big, never decoded (FR-001, FR-015).
  `FilePage.swift`, `FolderReader.swift`, and their specs
- [ ] T006 [US1] The web view an HTML page gets: its own address, our scripts and messages in our own world, saved data
  in memory; a new one going to or from an HTML page (FR-002, FR-003, FR-005, FR-016). `WebViewSetup.swift`,
  `PageView.swift`, `PageScript.swift`, `FindScript.swift`, `PaneLoader.swift`, and their specs
- [ ] T007 [US1] It shows once its own content is in; a load that fails says so by name; one that stops is loaded again
  once (FR-015, FR-016). `PageView.swift`, `PageViewSpec.swift`
- [ ] T008 [P] [US1] Open With for HTML, never the default, and plain `http:` in pages (FR-003, FR-012). `Info.plist`

## A page can't pry (US2, P1)

**Check**: the hostile page lists what it tried, and that it got nothing.

- [ ] T009 [US2] Moves go through `PageMove`; only his click is followed (FR-006, FR-007). `PageView.swift`, `page.js`,
  `PageViewSpec.swift`
- [ ] T010 [US2] Message boxes that he can stop; the camera, microphone, new windows and downloads refused.
  `PageDialogs.swift`, `PageDialogsSpec.swift`
- [ ] T011 [US2] Every attack in [research.md](research.md) against the app's own web view, each with a control
  (FR-004, FR-005, SC-002). `HostilePageSpec.swift`

## Everything else a page does (US3, P2)

**Check**: ⌘F, ⌘+, ⌥⌘U, a link, ⌘[, then save the file from an editor.

- [ ] T012 [US3] Find works, and notices a page changing itself (FR-009). `find.js`, `FindJSSpec.swift`
- [ ] T013 [US3] Whole-page zoom, by [data-model.md](data-model.md#pagesizing), kept apart from the source's text size
  (FR-010). `PageSizing.swift`, `SizeCommand.swift`, `WindowState.swift`, `Trail.swift`, `FolderWindowModel.swift`,
  `PageView.swift`, and their specs
- [ ] T014 [US3] The source, in older text encodings too (FR-011). `FilePage.swift`, `FolderReader.swift`, and their specs
- [ ] T015 [US3] Links pointed at and clicked, `#heading` links, and the place on Back and after a save (FR-007, FR-008,
  FR-012). `LinkTarget.swift`, `StatusLine.swift`, `PageNavigator.swift`, and their specs
- [ ] T016 [US3] A folder's `index.html` is its page (FR-014). `FolderLanding.swift`, `SelectionPreview.swift`, and their
  specs
- [ ] T017 [US3] The tint in dark mode, for a page with no background of its own (FR-013). `Theme.swift`, `page.js`, and
  their specs

## Finish

- [ ] T018 [P] The module table and decision log in `ARCHITECTURE.md`; `docs/spec.md` says HTML files show
- [ ] T019 `./scripts/lint` and `./scripts/coverage`; then walk [quickstart.md](quickstart.md) in the built app
- [ ] T020 Live review with Ken (SC-004), then merge

## Order

The foundation first, T003 last in it. US1 next, then US2 before anything is shown to anyone: US1 alone isn't safe to
ship. In US3 the tasks can go in any order.
