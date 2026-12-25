# Feature Specification: Text size

**Feature Branch**: `issue-72`

**Created**: 2026-12-25

**Status**: Draft

**Input**: Issue #72, milestone "Look and feel": "Text size (⌘+, ⌘−, ⌘0). The View menu items every
reading app has (Safari, Mail, Marked). From docs/hig-review.md (2026-12-05). A feature of its own
(Spec Kit)."

## Scope

**In:** making the text of the page in the main pane bigger or smaller, and putting it back.

**Out:** the sidebar's text, which follows the system's Sidebar icon size setting; choosing a font;
zooming images; text in kinds of file Viewmaster doesn't show yet (code, tables, PDFs: #56–#58),
each of which settles it when it's built.

## Clarifications

### Session 2026-12-25

- Q: Does ⌘+ make only the text bigger, or the whole page? → A: Whichever is standard; Ken: "I think
  text only, but again, is there standard behavior?" Text only is the standard for Apple's reading
  apps: Apple's guides give ⌘+ and ⌘− as text or font size in Books, Messages, Mail, News and Notes.
  Safari can do both.
- Q: Does a size apply to every window, one window or one note? → A: The note showing, and it isn't
  permanent. Ken: "if we choose a reasonable default, then changing text size is a per-document
  issue, because something doesn't fit or can't be read." He leans to it not being permanent, "a
  feeling only", so the live review is where it's tested. Picking another note goes back to the
  normal size, as it already resets Find and the place in the page.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Make the text comfortable to read (Priority: P1)

Ken is reading a note and the text is too small for the screen he's on. He presses ⌘+ until it's
comfortable, and keeps reading from the same place.

**Why this priority**: it's the feature.

**Independent Test**: open a long note with images, scroll partway, press ⌘+ a few times, then ⌘−,
then ⌘0.

**Acceptance Scenarios**:

1. **Given** a note is showing, **When** Ken presses ⌘+, **Then** its text gets one step bigger and
   rewraps to the pane, and images keep their size.
2. **Given** a note is showing, **When** he presses ⌘−, **Then** its text gets one step smaller.
3. **Given** the size has been changed, **When** he presses ⌘0, **Then** the text goes back to the
   theme's own size.
4. **Given** he's partway down a long note, **When** the size changes, **Then** what he was reading
   is still on screen.
5. **Given** a note is showing, **When** he opens the View menu, **Then** it lists Actual Size,
   Make Text Bigger and Make Text Smaller, with their shortcuts.

---

### User Story 2 - The next note is back to normal (Priority: P2)

Ken made one note's text smaller so a wide table fits. The next note he picks reads at the normal
size, with nothing to undo.

**Why this priority**: the first story works without it, but a size meant for one note would follow
him to the rest.

**Independent Test**: change the size, pick another note, then go back to the first; then change it
with a second window open, and quit and reopen.

**Acceptance Scenarios**:

1. **Given** he changed the size, **When** he picks another note, **Then** it shows at the normal
   size.
2. **Given** he changed a note's size and moved to another, **When** he goes back to the first,
   **Then** it's at the normal size.
3. **Given** two folder windows are open, **When** he changes the size in one, **Then** the other
   stays as it was.
4. **Given** he changed the size, **When** he quits and reopens Viewmaster, **Then** the open note
   comes back as he left it, size and place both.

---

### Edge Cases

- At the biggest or smallest size: the item that can't go further is dimmed.
- No page showing (no folder open, or a message): all of the items are dimmed.
- The note changes on disk: it updates in place at the size he chose.
- The find bar is open: it stays open, and the matches stay highlighted on the same text.
- A wide table or code block at a big size: it's still all reachable.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The View menu MUST list Actual Size (⌘0), Make Text Bigger (⌘+) and Make Text Smaller
  (⌘−), the names Safari and Stocks use. ⌘+ MUST work without holding Shift, as in other Mac apps.
- **FR-002**: Changing the size MUST change all of the page's text in proportion, headings, code
  and tables included, and leave images the size they were.
- **FR-003**: Text MUST rewrap to the pane at every size.
- **FR-004**: Changing the size MUST keep what was being read on screen.
- **FR-005**: The size MUST apply only to the note showing in that window. Showing another file or
  folder MUST go back to the normal size. The same note changing on disk doesn't reset it.
- **FR-006**: Actual Size MUST be the size the theme sets.
- **FR-007**: Items that can't act MUST be dimmed, not missing (HIG *Menus*).
- **FR-008**: A relaunch MUST bring the open note back at the size it had, with its place in the
  page. The size is kept in the app's own settings, never in the viewed folder (constitution II).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Ken can make a note comfortable to read without touching the mouse.
- **SC-002**: He never has to undo a size he set for another note.
- **SC-003**: Text can reach at least twice its normal size (HIG *Accessibility*: "at least 200
  percent").
- **SC-004**: In his longest note, each press shows its result with no noticeable wait.
- **SC-005**: Ken reviews it live, light and dark, and says it's what he wants.

## Assumptions

- The main pane shows rendered Markdown pages today, and those are what this covers: a note, or a
  folder's `README.md` or `index.md`.
- The size moves in fixed steps between a smallest and a biggest size (HIG *Scroll views*: "set
  appropriate maximum and minimum scale values"). The steps are chosen in the plan and judged in the
  live review.
- The theme's normal size is comfortable on all three of Ken's screens. If he keeps pressing ⌘+ on
  note after note, the normal size is what's wrong, and that's what changes.
- There's no toolbar button and no Settings control; neither was asked for.
