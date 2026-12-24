# Feature Specification: Find in the page

**Feature Branch**: `issue-71`

**Created**: 2026-12-23

**Status**: Draft

**Input**: Issue #71, milestone "Look and feel": "Edit > Find, as every reading app has. HIG: The
menu bar, Edit > Find. From docs/hig-review.md (2026-12-05)."

## Scope

**In:** finding text in the page the main pane is showing.

**Out:** searching across files or file names (#41, the Search milestone); Find and Replace, since
Viewmaster is a viewer; finding text in kinds of file Viewmaster doesn't show yet (code, tables,
PDFs: #56–#58), each of which settles it when it's built.

## Clarifications

### Session 2026-12-23

- Q: When the find bar is open and Ken picks another note, does it stay open and look there, or
  close? → A: It closes. Ken: "each change in note resets the search - close the search UI, show
  the file selected."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Find a word in a long note (Priority: P1)

Ken is reading a long note and wants the part about one thing. He presses ⌘F, types a word, sees
where it is on the page, and steps through the matches.

**Why this priority**: it's the feature. Without it, finding anything means scrolling and
scanning.

**Independent Test**: open a long note, press ⌘F, type a word that appears several times, and step
forward and back through every match, using only the keyboard.

**Acceptance Scenarios**:

1. **Given** a note is showing, **When** Ken presses ⌘F, **Then** the Mac's standard find bar
   appears, ready for typing.
2. **Given** the find bar is open, **When** he types a word that's on the page, **Then** the page
   shows a match, scrolling to it if it's out of view, and it stands out from the text around it.
3. **Given** a word with several matches, **When** he presses ⌘G or ⇧⌘G, **Then** the next or
   previous match shows; past the last it goes on from the first, and the other way round.
4. **Given** a word that isn't on the page, **When** he types it, **Then** the find bar says
   there's no match and the page stays where it is.
5. **Given** the find bar is open, **When** he presses Esc or clicks Done, **Then** it closes, the
   highlighting goes, and the page stays where it is.
6. **Given** the find bar is open, **When** he picks another file or folder, **Then** the find bar
   closes and what he picked shows, with nothing highlighted.

---

### User Story 2 - Find from the menu and from a selection (Priority: P2)

Find is where every Mac app keeps it, and a word already on the page can be looked for without
typing it.

**Why this priority**: standard commands Ken already knows from other apps; the first story works
without them.

**Independent Test**: do everything in the first story from the Edit menu; then select a word on
the page, press ⌘E, then ⌘G.

**Acceptance Scenarios**:

1. **Given** a note is showing, **When** Ken opens Edit > Find, **Then** it lists Find…, Find Next,
   Find Previous, Use Selection for Find and Jump to Selection, with their standard shortcuts.
2. **Given** a word is selected on the page, **When** he presses ⌘E and then ⌘G, **Then** the next
   place that word appears shows.
3. **Given** he copied a search with ⌘E in another app, **When** he presses ⌘G in Viewmaster,
   **Then** it looks for that text, as Mac apps share it.
4. **Given** the pane shows no page (no folder open, or a message), **When** he opens Edit > Find,
   **Then** the items that need a page are dimmed.

---

### Edge Cases

- The note changes on disk while the find bar is open: the page updates in place as it does today,
  and finding goes on in the new text.
- Two folder windows: each has its own find bar; ⌘F opens the one in the window in front.
- A match in text that's formatted partway through (`view**master**`): found as it reads on the
  page, not as it's typed in the file.
- Text the page doesn't show, such as front matter or a link's address: not found.
- A very long note: typing in the find bar never stalls.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: ⌘F MUST open the Mac's standard find bar over the page, not one of Viewmaster's own
  design (constitution IV, native Mac behavior).
- **FR-002**: Finding MUST look in the page as it reads on screen, not in the Markdown source.
- **FR-003**: The current match MUST be scrolled into view and stand out, in light and dark.
- **FR-004**: ⌘G and ⇧⌘G MUST go to the next and previous match, wrapping at the ends.
- **FR-005**: The find bar MUST say when there's no match (constitution V, no silent failures).
- **FR-006**: Edit > Find MUST list the standard items: Find… (⌘F), Find Next (⌘G), Find Previous
  (⇧⌘G), Use Selection for Find (⌘E) and Jump to Selection (⌘J) (HIG *The menu bar*). Find and
  Replace is left out: Viewmaster never edits a note.
- **FR-007**: Items that can't act MUST be dimmed, not missing (HIG *Menus*).
- **FR-008**: The search text MUST be shared with other apps the way Mac apps share it.
- **FR-009**: Finding MUST write nothing to the viewed folder (constitution II).
- **FR-010**: Showing another file or folder MUST reset the search: the find bar closes and its
  highlighting goes (Ken, 2026-12-23). The same note changing on disk doesn't reset it.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Ken can go from reading to the first match of a word without touching the mouse.
- **SC-002**: In his longest note, matches show as fast as he types.
- **SC-003**: For a word that appears a known number of times on the page, stepping through visits
  every one, once, before starting over.
- **SC-004**: Beside Safari, the find bar, the menu items and the shortcuts look and work the same.
- **SC-005**: Ken reviews it live, light and dark, and says it's what he wants.

## Assumptions

- Upper and lower case match each other unless the find bar's own options say otherwise, as in
  Safari.
- The main pane shows rendered Markdown pages today, and those are what Find covers: a note, or a
  folder's `README.md` or `index.md`.
- ⌘E is the Mac's standard shortcut for Use Selection for Find. `docs/spec.md` proposes ⌘E for
  opening the current file in its default app (#55, not built); that proposal needs another
  shortcut.
