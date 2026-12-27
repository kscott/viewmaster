# Tasks: Zoom buttons in the toolbar

**Input**: [spec.md](spec.md), [plan.md](plan.md), [research.md](research.md), [quickstart.md](quickstart.md)

**Tests**: none kept here for the app's part, which has no test target until #128, next. The tips' wording is Core's
and has its test.

## Phase 1: Setup

- [X] T001 Bring find's move to the status bar (#126) into this branch, so the toolbar has the room (FR-006)

## Phase 2: Zoom with the mouse (User Story 1, P1)

**Goal**: a click does what the shortcut does. **Check**: click both with a photo, then with a note.

- [X] T002 [US1] Write the two-button control in `Sources/ViewmasterApp/ZoomToolbarItem.swift`, on its own window's
  model (FR-001, FR-003)
- [X] T003 [US1] Put it at the right end of the toolbar in `Sources/ViewmasterApp/FolderWindowController.swift` (FR-002)

## Phase 3: See when there's nothing to zoom (User Story 2, P2)

**Goal**: dimmed when the menu item is. **Check**: each end of the zoom, then a file with no preview.

- [X] T004 [US2] Name and dim the buttons as the page changes, in `Sources/ViewmasterApp/ZoomToolbarItem.swift` (FR-004,
  FR-005)

## Phase 4: The buttons stay put (User Story 3, P2)

**Goal**: the toolbar never changes. **Check**: the narrowest window, sidebar showing and hidden, finding and not.

- [X] T005 [US3] Measure the toolbar in the app's own window at its narrowest, and click the buttons there, quick double
  clicks included (FR-006, SC-001, SC-002)

## Phase 5: Finish

- [X] T006 [P] Write it into `docs/spec.md` and `ARCHITECTURE.md`
- [X] T007 Lint, tests and Core coverage
- [X] T008 Live review with Ken (SC-003), then merge

## Order

T001 first. T002 and T004 share a file, so they go in order. T006 can go alongside anything.
