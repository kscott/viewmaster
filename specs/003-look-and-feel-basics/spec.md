# Feature Specification: Look and feel, the basics

**Feature Branch**: `issue-75`

**Created**: 2026-12-05

**Status**: Draft

**Input**: Issue #75, milestone "Look and feel". Ken, 2026-12-05: "the overall UI is nowhere
near where I want it" and "this is the basics of look and feel. once we get all functionality,
there needs to be a polish UI step." The folder window held to Apple's Human Interface
Guidelines (saved in `~/Notes/engineering/apple-hig/`), checked against Finder, Mail and Notes.
Inputs: `docs/hig-review.md` ("For the Look and feel spec") and issues #33–#39.

## Scope

**In:** the folder window's sidebar, title and toolbar, full screen, Settings, and what a
relaunch restores, in light and dark, on Ken's three screens.

**Out:** the later polish pass (milestone UI polish); Find, text size, Print and dragging out of
the sidebar (#71–#74, features of their own); window tabs (#36) and File > Open… (#37), which
stay open questions unless clarification pulls them in.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - A sidebar that reads like a Mac sidebar (Priority: P1)

Ken opens `~/Notes` and the sidebar looks and behaves like the sidebars he reads every day.
His model is Mail's, not Finder's (#33): icons in the accent color, rows the size macOS gives
sidebars, the current item always highlighted.

**Why this priority**: the sidebar is on screen the whole time, and it's the part Ken named.

**Independent Test**: open a folder beside Mail on the same screen; compare row height, text
and icon size, icon color and the highlight, light and dark; change System Settings >
Appearance > Sidebar icon size and the accent color, and watch the sidebar follow.

**Acceptance Scenarios**:

1. **Given** the Sidebar icon size setting is Small, Medium or Large, **When** a folder window
   is open, **Then** its rows, text and icons are the size Mail's are at that setting.
2. **Given** any accent color, **When** the sidebar shows, **Then** its folder and document
   icons are that color, as Mail's are, and follow a change without a relaunch.
3. **Given** the opened folder's own page is showing (no item selected), **When** Ken looks at
   the sidebar, **Then** something tells him he's at the top of the folder, rather than
   nothing being highlighted.
4. **Given** Finder's "Show all filename extensions" is off, **When** the sidebar lists
   `plan.md`, **Then** it reads `plan`; turned on, it reads `plan.md`.
5. **Given** a symlinked item, **When** it shows with colored icons, **Then** its link badge
   reads clearly on them, selected or not, light and dark (#28 revisited).

---

### User Story 2 - The window says where Ken is (Priority: P1)

The title tells Ken what he's reading, and the window's top edge looks like Finder's, Mail's
and Notes'.

**Why this priority**: today the title says "Notes" whatever is on the page; telling windows
and documents apart depends on it.

**Independent Test**: select a file, a subfolder and nothing; read the title each time; put the
window beside Mail and Notes and compare the top edge.

**Acceptance Scenarios**:

1. **Given** `doing.md` is selected in `~/Notes`, **When** Ken looks at the title, **Then** it
   names the file, with the folder shown as well, as Mail and Xcode do.
2. **Given** nothing is selected, **When** the folder's page shows, **Then** the title names
   the folder.
3. **Given** the window beside Finder, Mail and Notes, **When** Ken compares the line where the
   toolbar meets the content, **Then** Viewmaster's matches theirs.

---

### User Story 3 - Full screen uses the screen (Priority: P2)

On the ultrawide in full screen, the window's width goes to reading, not to empty margins, and
the sidebar and toolbar do what the decision on #34 and #39 says.

**Why this priority**: full screen on the ultrawide is where today's window looks worst, but
the panel decision has to come first.

**Independent Test**: enter full screen on the 2560×1080 screen with a long note open; check
how the width is used and where the sidebar and toolbar are.

**Acceptance Scenarios**:

1. **Given** full screen on the ultrawide, **When** a note shows, **Then** [NEEDS
   CLARIFICATION: full screen's panels: do the sidebar and toolbar slide away and come back at
   the edge, as the spec's "Native full screen" says (#34), or stay put at the size Ken gave
   them, his leaning toward fixed panels (#39)?]
2. **Given** full screen, **When** Ken moves into Split View beside an editor, **Then** both
   halves work and the page reflows to its half.

---

### User Story 4 - Settings and relaunch feel finished (Priority: P3)

Settings looks like a current Mac settings window, and a relaunch puts each note back where
Ken left it.

**Why this priority**: small, and noticed less often, but both are standard Mac behavior.

**Independent Test**: open Settings beside Mail's; scroll a long note, quit, relaunch.

**Acceptance Scenarios**:

1. **Given** Settings is open, **When** Ken looks at it, **Then** it's a form: labels leading,
   controls trailing, grouped, like Mail's and Finder's settings.
2. **Given** a note scrolled halfway, **When** Ken quits and relaunches, **Then** the note
   comes back at the same place.

---

### Edge Cases

- A name with no extension, or a name that's only an extension (`.env` with hidden files
  shown): shown whole, never empty.
- Two files that differ only by extension (`plan.md`, `plan.txt`) with extensions hidden: Ken
  can still tell them apart.
- Accent color "Multicolor": icons take the app's own accent, as Mail's do.
- A folder that can't be read, or a link back to a parent: its padlock or U-turn marker still
  reads against colored icons.
- Relaunch when the note has since shrunk or was deleted: no error; the page shows from the top,
  or the folder's page.
- The 13" Air: nothing in the toolbar or sidebar clips or overlaps at the window's minimum
  size.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Sidebar rows, text and icons MUST follow System Settings > Appearance > Sidebar
  icon size, as Mail's do (HIG *Sidebars*).
- **FR-002**: Sidebar icons MUST use the accent color and follow a change live (HIG
  *Sidebars*: "By default, sidebar icons use your app's accent color").
- **FR-003**: The sidebar MUST always show where Ken is, including when the opened folder's own
  page shows (HIG *Split views*: "persistently highlight the current selection").
- **FR-004**: Disclosure in the sidebar MUST be [NEEDS CLARIFICATION: Mail puts its disclosure
  chevrons at the leading edge and a click on the chevron only expands; the spec's settled
  "Clicking a folder opens it" has no disclosure triangles, a trailing chevron, and a click on
  the folder both opens and expands it. Which?]
- **FR-005**: File extensions in the sidebar MUST follow Finder's "Show all filename
  extensions" (HIG *File management*).
- **FR-006**: The link badge, padlock and U-turn markers MUST read clearly on colored icons,
  selected or not, light and dark.
- **FR-007**: The window title MUST name what's showing: the selected file, with its folder as
  well, or the folder when nothing is selected (HIG *Toolbars*).
- **FR-008**: Where the toolbar meets the content MUST match Finder, Mail and Notes (HIG
  *Toolbars*: "Reduce the use of toolbar backgrounds").
- **FR-009**: Full screen MUST use the width for reading, per the decision in User Story 3.
- **FR-010**: Settings MUST be a form: labels leading, controls trailing, grouped.
- **FR-011**: A relaunch MUST restore each open note's scroll position (HIG *Launching*).
- **FR-012**: The page itself MUST [NEEDS CLARIFICATION: does moving the page off Marked's
  styles (#35, Viewmaster's own look) belong in these basics, or wait for UI polish? Today the
  page is Marked's GitHub theme.]
- **FR-013**: Everything above MUST hold in light and dark, on the 2560×1080 ultrawide, the 13"
  Air and the 16" MacBook Pro.
- **FR-014**: The app MUST still write nothing into the viewed folder; restoring scroll
  positions keeps them in the app's own settings.

### Key Entities

- **Sidebar row**: an item's icon, name (with or without extension), markers (link, padlock,
  U-turn) and highlight.
- **Window title**: what's showing, and where it is.
- **Restored place**: per open note, how far down it was scrolled.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Side by side with Mail, at each of the three Sidebar icon sizes, Viewmaster's row
  height and icon size match Mail's to the point.
- **SC-002**: Changing the accent color or Finder's extension setting shows in an open window
  within a second, no relaunch.
- **SC-003**: In every state (file, subfolder, nothing selected) the title names what's showing
  and the sidebar shows where Ken is: no state with neither.
- **SC-004**: After a relaunch, every open note is back within a line of where it was.
- **SC-005**: Ken reviews the window live on all three screens, light and dark, beside Finder,
  Mail and Notes, and says it's the basics he wants.

## Assumptions

- Mail is the model for the sidebar (Ken, 2026-12-05, #33). Mail's unread counts and section
  headings have no counterpart in a folder of notes and aren't copied unless clarification says
  otherwise.
- The sidebar keeps the system's own sidebar material, as Mail's does; a page-colored sidebar
  (#38) is for themes later.
- The sidebar doesn't collapse on its own when the window narrows: Ken leans toward panels
  keeping their size (#39), so the HIG's suggestion to auto-collapse isn't taken.
- Window tabs (#36) and File > Open… (#37) stay as they are; both remain open questions.
- Carried to `/speckit-clarify` if they matter: icons per file kind or one document icon (#38);
  whether the title shows the folder as a subtitle or in the title itself.
