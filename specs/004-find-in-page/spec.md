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

### Session 2026-12-23, trying the trial build

- Q: Apple's find bar doesn't highlight or step through Viewmaster's pages. Our own bar, built from
  standard Mac controls, instead? → A: Yes.
- Q: How wide is the bar? → A: Compact, at the right. Ken, of one across the whole window: "looks
  bad, and is even worse in full screen."
- Q: Does the bar say which match he's on? → A: Yes, as "3 of 5", between the search field and the
  arrows.
- Q: Does it make a sound when nothing is found? → A: No. Ken: "did I ask for it?"
- Q: What do the recent searches list? → A: Each search once.
- Q: Which search options are there, and how long do they last? → A: Ignore Case, Wrap Around, and
  Contains, Starts With or Full Word. They last while the bar is open, then go back to the
  defaults (FR-013).
- Q: Is the search text shared with other windows and apps? → A: Yes. Ken: "stick with mac
  standard, even if it seems annoying."
- Q: What does ⌘F do when the bar is already open? → A: Goes back to the search field with its text
  selected, the Mac standard. It doesn't close the bar.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Find a word in a long note (Priority: P1)

Ken is reading a long note and wants the part about one thing. He presses ⌘F, types a word, sees
where it is on the page, and steps through the matches.

**Why this priority**: it's the feature. Without it, finding anything means scrolling and
scanning.

**Independent Test**: open a long note, press ⌘F, type a word that appears several times, and step
forward and back through every match, using only the keyboard.

**Acceptance Scenarios**:

1. **Given** a note is showing, **When** Ken presses ⌘F, **Then** a compact find bar appears at the
   right, under the title bar, ready for typing, and covers none of the page's text.
2. **Given** the find bar is open, **When** he types a word that's on the page, **Then** every match
   is highlighted, the current one more strongly and scrolled into view, and the bar says which it
   is: "1 of 5".
3. **Given** a word with several matches, **When** he presses ⌘G or ⇧⌘G, **Then** the next or
   previous match shows; past the last it goes on from the first, and the other way round.
4. **Given** a word that isn't on the page, **When** he types it, **Then** the find bar says
   there's no match, without a sound, and the page stays where it is.
5. **Given** the find bar is open, **When** he presses Esc or clicks Done, **Then** it closes, the
   highlighting goes, and the page stays where it is.
6. **Given** the find bar is open, **When** he picks another file or folder, **Then** the find bar
   closes and what he picked shows, with nothing highlighted.
7. **Given** the find bar is open and he has clicked in the page, **When** he presses ⌘F, **Then**
   he's back in the search field with its text selected.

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

### User Story 3 - Narrow a search, or repeat one (Priority: P3)

The search field's own menu holds the search options and the recent searches.

**Why this priority**: the defaults suit most searches; the first two stories work without it.

**Independent Test**: search with each option, close the bar, open it again and see the defaults
back; then pick an earlier search from the menu.

**Acceptance Scenarios**:

1. **Given** the find bar is open, **When** Ken opens the search field's menu, **Then** it lists
   Ignore Case, Wrap Around, Contains, Starts With and Full Word, with the ones in use checked, then
   the recent searches.
2. **Given** a search with matches, **When** he picks another option, **Then** the highlighting and
   the count change to suit it at once.
3. **Given** he picked Full Word, **When** he closes the bar and opens it again, or picks another
   note, **Then** Contains is back.
4. **Given** he searched for the same text more than once, **When** he opens the menu, **Then** it's
   listed once, the latest search first.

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

- **FR-001**: ⌘F MUST open a compact find bar at the right, under the title bar, made of standard
  Mac controls: search field, match count, arrows, Done. The page starts below it. With the bar
  already open, ⌘F MUST go back to the search field with its text selected. (Ken, 2026-12-23.
  Replaces "the Mac's standard find bar", which doesn't highlight or step through these pages.)
- **FR-002**: Finding MUST look in the page as it reads on screen, not in the Markdown source. A
  space matches a line break inside a paragraph, which shows as a space, but never a break between
  paragraphs. Quotation marks match straight or curly, whichever is typed, as in the Mac's own
  search (Ken, 2026-12-23: "match the standard").
- **FR-003**: Every match MUST be highlighted, in light and dark; the current one MUST stand out
  from the rest and be scrolled into view.
- **FR-004**: ⌘G, Return and the right arrow MUST go to the next match; ⇧⌘G, ⇧Return and the left
  arrow to the previous one. They wrap at the ends unless Wrap Around is off.
- **FR-005**: The find bar MUST say which match is current and how many there are ("3 of 5"), or
  that there's none ("Not found"; constitution V, no silent failures), in a space that keeps its
  width. Finding MUST never make a sound (Ken, 2026-12-23).
- **FR-006**: Edit > Find MUST list the standard items: Find… (⌘F), Find Next (⌘G), Find Previous
  (⇧⌘G), Use Selection for Find (⌘E) and Jump to Selection (⌘J) (HIG *The menu bar*). Find and
  Replace is left out: Viewmaster never edits a note. While the find bar shows a match, ⌘J goes back
  to the current one, since typing in the bar clears the page's selection (Ken, 2026-12-23).
- **FR-007**: Items that can't act MUST be dimmed, not missing (HIG *Menus*).
- **FR-008**: The search text MUST be shared between windows and with other apps the way Mac apps
  share it (Ken, 2026-12-23). Opening the bar shows the last search, selected, so typing replaces
  it. It never changes a bar that's already open.
- **FR-009**: Finding MUST write nothing to the viewed folder (constitution II).
- **FR-010**: Showing another file or folder MUST reset the search: the find bar closes and its
  highlighting goes (Ken, 2026-12-23). The same note changing on disk, or scrolling, doesn't reset
  it.
- **FR-011**: The search field's menu MUST offer Ignore Case, Wrap Around, and one of Contains,
  Starts With or Full Word. A change applies to the search in progress at once.
- **FR-012**: The search field's menu MUST list recent searches, each once, the latest first, until
  they're cleared or the app quits. Text still being typed isn't one until it's used.
- **FR-013**: Search options start as Ignore Case on, Wrap Around on and Contains, and MUST go back
  to that whenever the bar closes, so a forgotten option can't hide text that's on the page. ⌘G with
  the bar closed uses the defaults. Each window has its own bar, options and recent searches.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Ken can go from reading to the first match of a word without touching the mouse.
- **SC-002**: In his longest note, matches show as fast as he types.
- **SC-003**: For a word that appears a known number of times on the page, stepping through visits
  every one, once, before starting over.
- **SC-004**: Beside Safari, the menu items and the shortcuts work the same.
- **SC-005**: Ken reviews it live, light and dark, and says it's what he wants.

## Assumptions

- The main pane shows rendered Markdown pages today, and those are what Find covers: a note, or a
  folder's `README.md` or `index.md`.
- ⌘E is the Mac's standard shortcut for Use Selection for Find. `docs/spec.md` had proposed it for
  opening the current file in its default app (#55, not built), which now needs another shortcut.
