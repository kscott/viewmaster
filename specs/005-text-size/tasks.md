---
description: "Tasks for Text size"
---

# Tasks: Text size

**Input**: `specs/005-text-size/`: plan.md, spec.md, research.md, data-model.md,
contracts/core-api.md, contracts/page-script.md, quickstart.md, survey.md

**Tests**: required by the constitution (VI). A new Core file lands with its `<Name>Spec.swift` in the
same commit; the test is written first (interface, test, code).

**Branch**: `issue-72`, draft PR #94. Gates before every push: `./scripts/format`, `./scripts/lint`,
`./scripts/coverage` (gate 98%; report any drop from 99.5%). After each task Ken sees the code and
the test output, and says OK before the next starts. The trial's code, on the local `trial-72`
branch, isn't copied in.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: US1 make the text comfortable to read, US2 the next note is back to normal

---

## Phase 1: Foundational (blocks both stories)

- [ ] T001 `TextSize` in `Sources/ViewmasterCore/TextSize.swift` with
  `Tests/ViewmasterCoreTests/TextSizeSpec.swift`: `TextSize.percent` per data-model.md `TextSize`;
  the nearest step, both ends, moving each way, and reaching 200% (SC-003); reading back a stored
  size, one between steps, and one that can't be read
- [ ] T002 The size and the clearing rule in `Sources/ViewmasterCore/WindowState.swift` with
  `WindowStateSpec.swift` and `OpenFoldersSpec.swift`: `WindowState.textSize` and
  `WindowState.selection` per data-model.md `WindowState`; the same selection again clears nothing;
  windows stored before sizes existed come back, and so do windows with an unreadable size. The `if`
  in `Sources/ViewmasterApp/FolderWindowModel.swift` `apply` goes in the same commit (needs T001)

---

## Phase 2: User Story 1, make the text comfortable to read (P1)

**Goal**: FR-001–FR-004, FR-006, FR-007. **Independent test**: quickstart live review from "⌘+ a few
times" through "Keep pressing to each end".

- [ ] T003 [P] [US1] Styles in `Sources/ViewmasterCore/Resources/Theme/viewmaster.css` per
  contracts/page-script.md: the root's size on screen only, fixed side margins, long words wrap. A
  test in `Tests/ViewmasterCoreTests/ThemeFilesSpec.swift` that no bundled stylesheet sets a fixed
  text size outside print
- [ ] T004 [US1] `currentOnScreen` in `Sources/ViewmasterCore/Resources/Theme/find.js` and
  `setTextSize` in `viewmaster.js` per contracts/page-script.md: what's held still, repeated
  presses, the recheck, the new offset returned (needs T003)
- [ ] T005 [US1] Applying the size: `Sources/ViewmasterApp/FolderWindowModel.swift` changes it and
  says what can move; `FolderSplitViewController.swift` and `PaneView.swift` pass it on;
  `PageView.swift` applies a change of size alone, and on a load sets the size before the place. A
  press while a note loads never touches the page being left (needs T002, T004)
- [ ] T006 [US1] The menu: `Sources/ViewmasterApp/TextSizeItems.swift`, added inside the View menu
  group in `ViewmasterApp.swift`; dimmed at each end, at the normal size for Actual Size, and with no
  page showing (needs T005)
- [ ] T007 [US1] Measure a press on a page of a million characters: shown within 100 ms (plan,
  Performance Goals). Repeat the changes near the top of that page, where the trial once lost the
  place. Record both in `specs/005-text-size/research.md`

---

## Phase 3: User Story 2, the next note is back to normal (P2)

**Goal**: FR-005, FR-008. **Independent test**: quickstart, "pick the other note" through "quit and
reopen".

- [ ] T008 [US2] Storing the size with the place: `PageView.swift` hands the script's new offset to
  `FolderWindowModel.swift`, so quitting straight after a press keeps the two matched
- [ ] T009 [US2] Check in the built app, and fix in `PageView.swift` or `FolderWindowModel.swift` if
  needed: another note is normal, going back is normal, a second window is untouched, a relaunch
  brings the size and place back with no jump, and a change on disk keeps the size

---

## Phase 4: Finish

- [ ] T010 `ARCHITECTURE.md`: the module table; a decision log entry that the size is the page's base
  font size, so every theme sizes its text relative to it (#35, #61); the backlog item on calling the
  page from two places
- [ ] T011 Claude walks every step in `specs/005-text-size/quickstart.md` in the built app, in order
- [ ] T012 Live review with Ken: every step in `specs/005-text-size/quickstart.md`
- [ ] T013 PR ready, CI green, squash merge; `docs/spec.md` matches what was built; the local
  `trial-72` branch deleted

---

## Dependencies

- Foundational blocks both stories. US2 needs US1's way of applying the size.
- T001 → T002 → T005 → T006 → T007. T003 → T004 → T005. T005 → T008 → T009.

## Parallel work

- T003 can go beside T001 or T002: different files. Ken's OK between tasks sets the pace, so parallel
  tasks are shown to him together.

## Order of delivery

US1 with Foundational already works: sizes change, and the clearing rule and storage come with T002.
US2 makes the relaunch exact and proves the rest. Both go in the one PR, with one live review.
