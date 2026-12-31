# Feature Specification: Hidden files on demand

**Feature Branch**: `issue-54`

**Created**: 2026-12-30

**Status**: Draft

**Input**: Issue #54, milestone "Self-hosted". From [the product spec](../../docs/spec.md): "Items whose names start with
`.` are hidden by default, as in Finder. A toggle shows all files so the hidden ones are available, using Finder's own
shortcut (⌘⇧.), remembered per window. With hidden files shown, a `.git` folder appears in its place but dimmed: it
doesn't expand, and its contents are never listed or previewed. Viewmaster isn't a source control tool."

## Scope

**In:** showing and hiding items whose names start with `.` in a window's sidebar, and how `.git` looks and behaves
when they show.

**Out:** items the Mac hides some other way, with no `.` in front of the name; a setting for what new windows start
with; anything that reads a project's history or changes, which is the Inspector's (#48).

## Clarifications

### Session 2026-12-30

- Q: He's reading a hidden file and hides hidden items. What happens to the page? → A: It stays. Nothing is selected in
  the sidebar until hidden items show again.
- Q: What happens when he clicks `.git`? → A: Nothing. It can't be selected, and the arrow keys skip it.
- Q: How do the other hidden items look? → A: Like any other item. Only `.git` is dimmed, so dimmed always means it
  can't be opened.
- Q: A folder's page of counts is showing when he shows or hides hidden items. Does it change? → A: The counts update,
  to match the sidebar. No other page changes.
- Q: What about ways into `.git` other than the sidebar and links? → A: `.git` and everything in it is dimmed in the Open
  dialog. Reached any other way, the page says Viewmaster doesn't show what's inside `.git`.
- Q: (Live review) Does `.git` have a folder icon? → A: No, a line with a branch coming off it: a folder
  looks like something to click.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Read a hidden file (Priority: P1)

Ken is reading a project in Viewmaster and wants a file in `.claude` or `.github`. He presses ⌘⇧., the hidden items
appear in the sidebar, and he picks the file and reads it like any other. He presses ⌘⇧. again and they're gone.

**Why this priority**: it's the whole request. Much of what he works with while building Viewmaster is in hidden folders.

**Independent Test**: open a folder holding hidden files and folders, press ⌘⇧., read a file inside a hidden folder,
and press ⌘⇧. again.

**Acceptance Scenarios**:

1. **Given** a folder he hasn't opened before, **When** its window opens, **Then** nothing whose name starts with `.`
   is in the sidebar.
2. **Given** hidden items aren't showing, **When** he presses ⌘⇧., **Then** they appear in the sidebar, in every folder,
   each where its name puts it among the folders or the files.
3. **Given** hidden items are showing, **When** he clicks a hidden folder or file other than `.git`, **Then** it opens,
   expands and shows exactly as one that isn't hidden would.
4. **Given** hidden items are showing, **When** he presses ⌘⇧. again, **Then** they leave the sidebar, and everything
   else in it stays as it was: the same folders open, at the same place.
5. **Given** he's reading an item that isn't hidden, **When** he shows or hides hidden items, **Then** the page doesn't
   change or move.
6. **Given** he's reading a hidden item, **When** he hides hidden items, **Then** the page stays where it is and nothing
   is selected in the sidebar. When he shows them again, the item is selected.

---

### User Story 2 - Each window remembers (Priority: P2)

He keeps hidden items showing in the window on a project and hidden in the one on his notes. Both are as he left them
the next day.

**Why this priority**: without it he'd press ⌘⇧. again every time he opened the project.

**Independent Test**: show hidden items in one of two windows, quit, and open Viewmaster again.

**Acceptance Scenarios**:

1. **Given** two windows, **When** he shows hidden items in one, **Then** the other doesn't change.
2. **Given** hidden items are showing in a window, **When** he quits and opens Viewmaster again, **Then** they're
   showing in that window, and the hidden item he was reading is still selected and showing.

---

### User Story 3 - `.git` is there, and closed (Priority: P2)

With hidden items showing, he sees that a folder is a git project, and never ends up inside git's own files.

**Why this priority**: every project he opens has one, and what's in it isn't for reading.

**Independent Test**: show hidden items in a git project, then try to open `.git` with the mouse and the keyboard.

**Acceptance Scenarios**:

1. **Given** hidden items are showing in a git project, **When** he looks at the sidebar, **Then** `.git` is in its place
   by name, dimmed, with no chevron.
2. **Given** `.git` is in the sidebar, **When** he clicks it, **Then** nothing happens: the selection and the page stay as
   they were.
3. **Given** the item above or below `.git` is selected, **When** he moves past it with the arrow keys, **Then** the
   selection skips `.git`.
4. **Given** hidden items are showing, **When** he looks at the other hidden items, **Then** they look like any other
   item.

---

### Edge Cases

- A hidden file is added, changed or removed on disk while hidden items show: the sidebar follows, as for any other
  file. While they're hidden, the sidebar doesn't change.
- A link in a note leads to a hidden file while hidden items aren't showing: the file shows and nothing in the sidebar
  is selected, as now.
- Back leads to a hidden file while hidden items aren't showing: the same.
- A folder that was open inside a hidden folder: it's open again the next time hidden items show.
- `.git` is a file, not a folder, as in a submodule or a worktree: it's treated the same as the folder.
- A very large hidden folder, such as `.build`: showing hidden items doesn't freeze the window.
- The Open dialog is in front: ⌘⇧. shows hidden items in the dialog, as in every Mac app, not in the window behind it.
- No folder is open in the window: the menu item is dimmed.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Items whose names start with `.` MUST be left out of the sidebar unless the window is showing hidden items.
- **FR-002**: ⌘⇧. MUST show hidden items in the window in front when they're hidden, and hide them when they're showing.
- **FR-003**: The View menu MUST have the same command, named for what it will do: Show Hidden Files or Hide Hidden Files.
- **FR-004**: When showing, a hidden item MUST be listed by the same order as any other: folders first, then files, each
  by name.
- **FR-005**: A hidden item other than `.git` MUST open, expand, show, find, zoom and update as the same item would if it
  weren't hidden.
- **FR-006**: Showing or hiding hidden items MUST NOT change the page, the open folders or the sidebar's place, even
  when the page is a hidden item's. The one exception is a folder's page of counts (FR-009).
- **FR-007**: Each window MUST keep its own choice, through quitting and opening Viewmaster again. A window with no
  choice remembered starts with hidden items hidden.
- **FR-008**: With hidden items showing, `.git` MUST be in the sidebar, dimmed, with a line and a branch for its icon and
  no chevron, and MUST NOT be selectable by mouse or keyboard. No other hidden item is dimmed. Viewmaster MUST NOT list
  or show anything inside `.git`.
- **FR-009**: A folder's page that counts what's in the folder MUST count what the sidebar lists, and update when hidden
  items are shown or hidden.
- **FR-010**: Nothing MUST be written to the folder being viewed.
- **FR-011**: The Open dialog MUST dim `.git` and everything inside it. When a file handed in, Back or a restored window
  leads to `.git` or inside it, the page MUST say Viewmaster doesn't show what's inside `.git`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: From a window with hidden items hidden, Ken reaches a file in `.claude` with one shortcut and the same clicks
  any other file takes.
- **SC-002**: In the Viewmaster project itself, hidden items appear within a second of ⌘⇧., and the window never stops
  responding.
- **SC-003**: No click, key press or arrow key in the sidebar shows anything from inside `.git`.
- **SC-004**: Ken reviews it live and says it's what he wants.

## Assumptions

Claude's choices, confirmed by Ken, 2026-12-30:

- The View menu item (FR-003). Finder has only the shortcut, but in Viewmaster a command with no menu item can't be
  found.
- "Hidden" goes by the `.` alone, as the product spec says. Finder also hides items marked hidden without one, and
  Viewmaster goes on listing those.
- `.DS_Store` shows along with the rest, as in Finder.
- A link in a note that leads inside `.git` isn't followed, and the status bar says so.
