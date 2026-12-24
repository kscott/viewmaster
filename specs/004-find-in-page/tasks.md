---
description: "Tasks for Find in the page"
---

# Tasks: Find in the page

**Input**: `specs/004-find-in-page/`: plan.md, spec.md, research.md, data-model.md,
contracts/core-api.md, contracts/page-script.md, quickstart.md, survey.md

**Tests**: required by the constitution (VI). Every new Core file lands with its
`<Name>Spec.swift` in the same commit; the test is written first (interface, test, code).

**Branch**: `issue-71`. Gates before every push: `./scripts/format`, `./scripts/lint`,
`./scripts/coverage` (gate 98%; report any drop from 99.4%). After each task Ken sees the code and
the test output, and says OK before the next starts. The trial's code isn't copied in.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: US1 find a word in a long note, US2 find from the menu and from a selection, US3
  narrow a search or repeat one

---

## Phase 1: Setup

- [X] T001 Open the draft PR for `issue-71`: title "Find in the page (#71)", body "Closes #71"

---

## Phase 2: Foundational (blocks every story)

- [X] T002 [P] `FindOptions` in `Sources/ViewmasterCore/FindOptions.swift` with
  `Tests/ViewmasterCoreTests/FindOptionsSpec.swift`: defaults per data-model.md
  `FindOptions.ignoresCase`, `FindOptions.wrapsAround`, `FindOptions.match`
- [X] T003 `FindPattern` in `Sources/ViewmasterCore/FindPattern.swift` with `FindPatternSpec.swift`
  (needs T002): text escaped, so `a.b` and `(` are looked for as typed; case; Starts With and Full
  Word with accented letters, digits and underscore; none for empty text. The specs run the pattern
  over sample text in JavaScriptCore, the page's own engine (research R5)
- [X] T004 [P] `PaneContent.showsPage` in `Sources/ViewmasterCore/PaneContent.swift` with
  `PaneContentSpec.swift`: true for a page, false for every other case

---

## Phase 3: User Story 1, find a word in a long note (P1)

**Goal**: FR-001–FR-005, FR-009, FR-010, and FR-008 for the bar's own text. **Independent test**:
quickstart live review from "⌘F from the sidebar" through "Change the note on disk".

### Core (tests first)

- [X] T005 [P] [US1] `FindPosition` in `Sources/ViewmasterCore/FindPosition.swift` with
  `FindPositionSpec.swift`: `FindPosition.count` and `FindPosition.current` per data-model.md;
  `moved` both ways, at each end, with and without wrapping, and with no matches; `label`;
  `updated(count:)` when there are more, fewer or none
- [X] T006 [US1] `find.js` in `Sources/ViewmasterCore/Resources/Theme/`: `search`, `show`, `clear`,
  `pageChanged` per contracts/page-script.md; the text index, single pass and `StaticRange`
  (research R4); what's on screen marked first, the rest in batches a new search drops
- [X] T007 [US1] Highlight colors, light and dark, as `background-color` in
  `Sources/ViewmasterCore/Resources/Theme/viewmaster.css` (research R2)
- [X] T008 [US1] Load the script: `Sources/ViewmasterCore/ThemeFiles.swift` and
  `PageBuilder.swift` with `ThemeFilesSpec.swift` and `PageBuilderSpec.swift`; a missing file is
  reported as the others are; `SOURCES.md` lists it

### App

- [X] T009 [US1] `FindPasteboard` in `Sources/ViewmasterApp/FindPasteboard.swift`: reads and writes
  the shared search text (research R8)
- [X] T010 [US1] `PageFinder` in `Sources/ViewmasterApp/PageFinder.swift`: runs the pattern in the
  page, holds options and position, steps, ignores an answer to an earlier search; a script failure
  is said in the bar (constitution V)
- [X] T011 [US1] `FindBarController` in `Sources/ViewmasterApp/FindBarController.swift`: search field,
  count in a space that keeps its width, arrows, Done, compact at the right; Return, ⇧Return and Esc
  taken before AppKit can beep; focus to the field on open, to the page on close
- [X] T012 [US1] `FolderSplitViewController`: hosts the bar; the page starts where the bar really
  ends, with even space above and below the controls (research R3); closes it when a different
  document shows or no page does, never for a scroll or an update on disk (research R6)
- [X] T013 [US1] `PageView`: tells the finder when a page has loaded and after an update in place;
  the full load after a failed update keeps the search
- [X] T014 [US1] Find… (⌘F), Find Next (⌘G) and Find Previous (⇧⌘G) in
  `Sources/ViewmasterApp/FindCommands.swift`, added in `ViewmasterApp.swift`, acting on the window in
  front through `FrontFolderWindow.swift`; dimmed per research R10
- [X] T015 [US1] Full screen: find out whether the title bar is darker than the page there without the
  find bar; fix it if the bar causes it, in `FolderSplitViewController.swift`; otherwise file it as
  its own issue
- [X] T016 [US1] Measure typing on a page of a million characters, one letter and a word: each
  keystroke answered within 50 ms (plan, Performance Goals); record it in research.md R4

**Checkpoint**: Claude checks the whole app (research R7) and pictures of the window, then Ken
reviews this story live.

---

## Phase 4: User Story 2, find from the menu and from a selection (P2)

**Goal**: FR-006–FR-008. **Independent test**: quickstart, "Select a word" and "Edit > Find with no
page showing".

- [X] T017 [US2] `find.js`: `showSelection`, and `viewmasterSelection` posted when the selection comes
  or goes
- [X] T018 [US2] `PageView.swift` passes the selection report to `PageFinder.swift`
- [X] T019 [US2] Use Selection for Find (⌘E) and Jump to Selection (⌘J) in `FindCommands.swift`,
  dimmed with nothing selected; ⌘G with the bar closed uses the shared text and default options

---

## Phase 5: User Story 3, narrow a search or repeat one (P3)

**Goal**: FR-011–FR-013. **Independent test**: quickstart, "Each option" and "Search the same thing
again".

- [X] T020 [P] [US3] `RecentSearches` in `Sources/ViewmasterCore/RecentSearches.swift` with
  `RecentSearchesSpec.swift`: `RecentSearches.texts` per data-model.md; adding, repeating in another
  case, empty text, clearing
- [X] T021 [US3] The search field's menu in `FindBarController.swift`: the options with those in use
  checked, then the recent searches, with a separator above Clear Recent Searches; a change applies
  at once
- [X] T022 [US3] `PageFinder.swift`: options back to the defaults when the bar closes; recent searches
  added on Return, an arrow or a pick from the menu (research R9)

---

## Phase 6: Finish

- [X] T023 `ARCHITECTURE.md`: module table, and a decision log entry on why the bar is our own
- [X] T024 Live review with Ken: every step in quickstart.md
- [X] T025 PR ready, CI green, squash merge; `docs/spec.md` matches what was built

---

## Dependencies

- Foundational blocks every story. US2 and US3 each need US1's bar and finder, not each other.
- In US1: T006 before T007 and T008; T009 before T010; T010 before T011–T014; T012 before T015;
  T006 and T010 before T016.

## Parallel work

- T002 and T004 together. T005 beside T006. T020 any time after Foundational.
- Ken's OK between tasks sets the pace, so parallel tasks are shown to him together.

## Order of delivery

US1 alone is a useful Find, and the first live review. US2 and US3 follow on the same branch; the PR
merges once, with all of them.
