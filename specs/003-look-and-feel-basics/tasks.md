---
description: "Tasks for Look and feel, the basics"
---

# Tasks: Look and feel, the basics

**Input**: `specs/003-look-and-feel-basics/`: plan.md, spec.md, research.md, data-model.md,
contracts/core-api.md, quickstart.md, survey.md

**Tests**: required by the constitution (VI). Every new Core file lands with its
`<Name>Spec.swift` in the same commit; the test is written first (interface, test, code). Core
specs use temporary folders and in-memory values.

**Branch**: `issue-75`. Gates before every push: `./scripts/format`, `./scripts/lint`,
`./scripts/coverage` (gate 98%; report any drop from 99.3%).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: US1 a sidebar like a Mac sidebar, US2 the window says where Ken is, US3 Settings
  and relaunch

---

## Phase 1: Setup

- [X] T001 Open the draft PR for `issue-75`: title "Look and feel, the basics (#75)", body
  "Closes #75" (#77)

---

## Phase 2: Foundational (blocks US1)

- [X] T002 `Theme` page colors, sidebar tint and accent in `Sources/ViewmasterCore/Theme.swift`
  with `Tests/ViewmasterCoreTests/ThemeSpec.swift`: data-model.md `Theme.page`,
  `Theme.sidebarTint` (0…1, starts 0.5), `Theme.accent` (starts `#7a0c12`), `RGBColor`,
  `ThemeColor`; a test that reads the bundled `github.css` and checks `Theme.github.page`
  matches its light and dark page backgrounds (plan Complexity Tracking). 2026-12-08: page
  colors, tint and the stylesheet check removed with the wash (research R5); the accent is the
  system's Red, light and dark

---

## Phase 3: User Story 1, a sidebar like a Mac sidebar (P1)

**Goal**: FR-001–FR-006, FR-017, FR-018. **Independent test**: quickstart steps 1–6, 10, 12.

### Core (tests first)

- [X] T003 [US1] `OutlineRow` folder row in `Sources/ViewmasterCore/OutlineRow.swift` with
  `OutlineRowSpec.swift`: data-model.md `OutlineRow.content` `.folder`, `OutlineRow.id`,
  `OutlineRow.isFolderRow`, `OutlineRow.item` nil for it; `Marker` doc says "where the
  disclosure would be"
- [X] T004 [US1] `Outline.rows` emits the folder row first, tree at depth 0, in
  `Sources/ViewmasterCore/Outline.swift` with `OutlineSpec.swift` (research R2); an empty
  folder: folder row, then the note
- [X] T005 [US1] `Outline.clicked` on the folder row selects nil; ⌘-click on it changes nothing
  (`OutlineSpec.swift`)
- [X] T006 [US1] `Outline.toggled(_:state:)`: expands or collapses a folder that can expand,
  selection unchanged; a file, the folder row, a padlock or U-turn folder: no change
  (`OutlineSpec.swift`)
- [X] T007 [US1] `Outline.key` reaches the folder row: up from the first tree row, left on an
  unopened depth-0 row, down from the folder row to the first tree row, up from the folder row
  stays; replace the "up with nothing selected selects the last row" test
  (`OutlineSpec.swift:217`) (research R2)
- [X] T008 [US1] `Outline.children(of:in:)`: the folder row and top level for nil; a folder's
  direct children; none for a file or a closed folder (`OutlineSpec.swift`)
- [X] T009 [P] [US1] `SidebarSymbol` in `Sources/ViewmasterCore/SidebarSymbol.swift` with
  `SidebarSymbolSpec.swift`: data-model.md `SidebarSymbol.name(for:)`, the research R4 table,
  case-insensitive, `doc` for `design.sketch` and for a name with no extension; header comment
  says why it isn't `FileKind`

### App

- [X] T010 [US1] `SidebarCells.swift` in `Sources/ViewmasterApp/`: the row cell (symbol from
  `SidebarSymbol`, tinted with the accent; name with its extension, middle truncation; the link
  badge moved from `SidebarView.swift`; the padlock and U-turn at the trailing edge, with the
  U-turn's tooltip, per Ken 2026-12-08) and the row view drawing the folder row's separator
  (research R1)
- [X] T011 [US1] `SidebarOutlineController.swift` in `Sources/ViewmasterApp/`: `NSOutlineView`
  source list, `rowSizeStyle = .default`, data source from `Outline.children(of:in:)`; clicks
  to `model.didClick`, disclosure (`shouldExpandItem`/`shouldCollapseItem`) to
  `model.didToggle` returning false, arrow keys to `model.didPress`; selection set from
  `state.selection` (nil: the folder row); expansion matched to `state.expanded` after each
  answer; separator below the folder row; first click and focus on open as today
- [X] T012 [US1] `FolderWindowModel`: remove `highlightedPath` and `listDidHighlight`; add
  `didToggle(_:)` (`Outline.toggled`)
- [X] T013 [US1] `FolderSplitViewController`: the sidebar item hosts `SidebarOutlineController`;
  the outline's background clear over a view filled with `Theme.page` at `Theme.sidebarTint`,
  light or dark with the appearance (research R5). 2026-12-08: the wash removed; the outline
  sits on the system's glass
- [X] T014 [US1] Accent: system accent for the symbols, `Theme.accent` under Multicolor
  (research R6 route 1); confirm both live; fall back to route 2 if route 1 fails. Route 1
  confirmed under Multicolor, 2026-12-08; a named system accent is checked in T016
- [X] T015 [US1] Delete `Sources/ViewmasterApp/SidebarView.swift` (rows, `SidebarLayout`,
  `SidebarNoteRow` replaced; badge moved in T010)
- [X] T016 [US1] Live check before US2: steps 1–6, 10, 12 of quickstart.md on primo, light and
  dark; padlock and U-turn aligned at all three Sidebar icon sizes

---

## Phase 4: User Story 2, the window says where Ken is (P1)

**Goal**: FR-007, FR-008. **Independent test**: quickstart steps 7–9, 11.

- [X] T017 [P] [US2] `WindowTitle` in `Sources/ViewmasterCore/WindowTitle.swift` with
  `WindowTitleSpec.swift`: data-model.md `WindowTitle.text(root:selection:)`: nil gives the
  folder's name; a top-level file; three folders deep; extensions kept; no trailing slash shown
- [X] T018 [US2] `FolderWindowModel.title` from `WindowTitle`; `FolderWindowController` observes
  it and sets `window.title` and `representedURL` (the file, or the folder for nil) on every
  change (research R3)
- [X] T019 [US2] Check how AppKit truncates a long title: at the end. Left as AppKit does it, no
  label of our own (Ken, 2026-12-21; research R3)
- [X] T020 [US2] Where the toolbar meets the content, side by side with Finder, Mail and Notes;
  adjust `titlebarSeparatorStyle` only if it differs (research R10). The title bar's color
  must match the page under it, as Mail's and Notes' do (Ken, 2026-12-13: it doesn't now).
  Done 2026-12-21: the page runs under the bar, and the sidebar heading scrolls with the tree.
  Panes without a page keep the system's slightly lighter bar (Ken: "it's a shade, not hard cut")

---

## Phase 5: User Story 3, Settings and relaunch (P3), with the backlog items

**Goal**: FR-010, FR-011, FR-014, FR-015, FR-016. **Independent test**: quickstart 13–15.

- [X] T021 [P] [US3] `PagePlace` in `Sources/ViewmasterCore/PagePlace.swift` with
  `PagePlaceSpec.swift`: data-model.md `PagePlace.file`, `PagePlace.offset` (negative stored
  as 0), `PagePlace.offset(for:)` (same file: the offset; another file or nil: nil)
- [X] T022 [US3] `WindowState.place` (optional) in `Sources/ViewmasterCore/WindowState.swift`
  with `WindowStateSpec.swift` and `OpenFoldersSpec.swift`: round trip with a place; JSON in
  today's shape (no `place`) still decodes with every other field kept
- [X] T023 [US3] `viewmaster.js`: post `{offset}` to `viewmasterScroll` 250 ms after scrolling
  stops (contracts/core-api.md); header comment updated
- [X] T024 [US3] `PageView`/`PageCoordinator`: register the message handler; hand offsets to
  the model (`didScroll`), which sets `place` for the shown file; on a load for a new
  `documentID`, scroll to `place.offset(for:)` after `didFinish`; never on an in-place update
- [X] T025 [US3] `FolderWindowModel`: `place` cleared when the selection moves to another file;
  `PaneView` passes the restore offset through
- [X] T026 [P] [US3] `SettingsView`: `.formStyle(.grouped)`, sized by content; chooser with
  `beginSheetModal(for:)` on its own window (FR-016)
- [X] T027 [P] [US3] Cascade: a new folder window with no saved frame cascades from the window
  in front (`cascadeTopLeft(from:)`); the first still centers (research R9)

---

## Phase 6: Polish

- [X] T028 `ARCHITECTURE.md`: decision-log entries (the `NSOutlineView` sidebar ending the #21
  workaround; plain system glass, the wash tried and dropped (#78), and the accent as the system's
  Red; title as a path following the selection; page
  place in window state; cascade); close the backlog entries for `NSOutlineView`, window
  cascade and the app-modal chooser; module table
- [X] T029 `docs/hig-review.md`: mark each "For the Look and feel spec" finding settled, with
  where
- [X] T030 Gates: `./scripts/format`, `./scripts/lint`, `./scripts/coverage`; report Core
  coverage against 99.3%
- [X] T031 `./scripts/build-app`; walk all fifteen quickstart steps myself first and fix what
  doesn't work. 2026-12-21: the steps Ken signed off in T016 and T018 weren't repeated; the
  smallest window and a 1440×840 one checked on primo, not on the laptops
- [X] T032 Live review with Ken on the three screens, light and dark (accent and glass settled
  2026-12-08); his OK closes #75. OK 2026-12-21, on the ultrawide; the laptops get only released
  versions, so they're checked after the next release (their own issue)

---

## Dependencies

- T002 before T013 and T014. T003–T008 in order (same files). T009, T017, T021 any time.
- US1 (T003–T016) before US2's live checks (T019, T020): the title label sits in the toolbar
  beside the sidebar.
- US3 Core (T021, T022) before T024, T025. T026, T027 independent.
- Polish last.

## Parallel examples

- T009 `SidebarSymbol`, T017 `WindowTitle`, T021 `PagePlace`: three new Core files, no shared
  code.
- T026 Settings and T027 cascade: separate files.

## Implementation strategy

US1 first: it's the biggest change (the outline view) and the part Ken named. Check it live
(T016) before building on it. Then US2, then US3 and the backlog items. One PR, squash-merged
after Ken's live review.
