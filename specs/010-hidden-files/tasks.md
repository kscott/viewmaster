# Tasks: Hidden files on demand

**Input**: design documents in `specs/010-hidden-files/`

**Tests**: required (constitution VI). Each task writes its specs with its code, and both land in one commit. A new
app test is run once against its behavior broken on purpose, and has to fail.

**Format**: `[P]` can be done alongside its neighbors; `[US…]` is the user story in [spec.md](spec.md). Core files are in
`Sources/ViewmasterCore/`, app files in `Sources/ViewmasterApp/`, specs in `Tests/ViewmasterCoreTests/` and
`Tests/ViewmasterAppTests/`.

Built straight through; Ken reviews the finished feature live.

## Setup

- [X] T001 Try ⌘⇧. with an Open dialog in front, in a throwaway app outside the repo, and write what it does into
  [research.md](research.md)

## Foundation

Everything else needs these.

- [X] T002 [P] Whether a path is git's own, and whether an item is hidden or git's, by
  [data-model.md](data-model.md#an-item). `GitFiles.swift`, `FolderItem.swift`, and their specs
- [X] T003 The tree holds hidden items, and git's folder is closed without being read; a listing step picks what a window
  lists, by [data-model.md](data-model.md#a-folders-contents). `FolderListing.swift`, `FolderContents.swift`,
  `FolderTree.swift`, and their specs
- [X] T004 The window's choice, `WindowState.showsHiddenItems` in [data-model.md](data-model.md#the-windows-choice), read
  from state stored before it existed too. `WindowState.swift`, `WindowStateSpec.swift`

## Read a hidden file (US1, P1)

**Check**: in this project, ⌘⇧., read a file in `.claude`, ⌘⇧. again; the page stays and the sidebar doesn't jump.

- [X] T005 [US1] Rows leave hidden items out, or add them once they've been read; chevrons and "Empty folder" go by
  what's listed; the folders above the selection are read (FR-001, FR-004, FR-006). `Outline.swift`, `OutlineSpec.swift`
- [X] T006 [US1] A folder's page counts what's listed; a hidden note deleted from a folder never listed says it was
  removed (FR-009). `SelectionPreview.swift`, `PaneContent.swift`, and their specs
- [X] T007 [US1] The model changes the choice, and asks for a page of counts again (FR-002, FR-006, FR-009).
  `FolderWindowModel.swift`, `SidebarOutlineControllerSpec.swift`
- [X] T008 [US1] The row at the top of the sidebar stays there when rows come and go (FR-006).
  `SidebarOutlineController.swift`, `SidebarOutlineControllerSpec.swift`
- [X] T009 [US1] View > Show Hidden Files and Hide Hidden Files, with ⌘⇧., dimmed with no folder open, and leaving the
  Open dialog its own as T001 found (FR-002, FR-003). `HiddenItemsItem.swift`, `HiddenItemsItemSpec.swift`,
  `ViewmasterApp.swift`

## Each window remembers (US2, P2)

**Check**: show them in one of two windows, quit, reopen.

- [X] T010 [US2] Two windows keep their own choice, and a relaunch brings back the choice and the hidden file showing
  (FR-007). `AppDelegateSpec.swift`

## `.git` is there, and closed (US3, P2)

**Check**: nothing done to `.git` in the sidebar, by link, in the Open dialog or handed in shows what's inside.

- [X] T011 [US3] A row for git's can't be selected, by [data-model.md](data-model.md#a-row): clicks do nothing and arrow
  keys skip it (FR-008). `OutlineRow.swift`, `Outline.swift`, and their specs
- [X] T012 [US3] That row is dimmed, icon and name, is never highlighted, and is unavailable to VoiceOver (FR-008).
  `SidebarCells.swift`, `SidebarOutlineController.swift`, and their specs
- [X] T013 [US3] A kind for git's files: the Open dialog dims them, a file handed in opens its project, and a link says
  so in the status bar (FR-008, FR-011). `FileFacts.swift`, `LinkTarget.swift`, `StatusLine.swift`,
  `PageNavigator.swift`, their specs, and the specs of `OpenDialogChoice` and `OpenRequest`
- [X] T014 [US3] However it's reached, the page says Viewmaster doesn't show what's inside `.git` (FR-011).
  `SelectionPreview.swift`, `PaneContent.swift`, and their specs

## Finish

- [X] T015 [P] The module table and a decision log entry in `ARCHITECTURE.md`
- [X] T016 `./scripts/lint` and `./scripts/coverage`; then walk [quickstart.md](quickstart.md) in the built app
- [ ] T017 Live review with Ken (SC-004), then merge

## Order

T001 first, since T009 depends on what it finds. Then the foundation, in order. US1 comes next. US2 needs only US1's
model. In US3, T011 comes before T012, and T013 and T014 can go in either order. US1 alone is already worth having,
except that `.git` would look openable.
