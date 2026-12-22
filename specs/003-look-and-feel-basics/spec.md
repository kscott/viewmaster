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

**In:** the folder window's sidebar, title and toolbar, Settings, and what a relaunch
restores, in light and dark, on Ken's three screens.

**Out:** the later polish pass (milestone UI polish), including the page's own look: it stays
a copy of Marked's GitHub theme until then (Ken, 2026-12-05; #35); full screen, which stays as it is "until
we get more types of panels and rendering" (Ken, 2026-12-05; #34, #39); Find, text size, Print and dragging out of
the sidebar (#71–#74, features of their own); window tabs (#36) and File > Open… (#37), which
stay open questions unless clarification pulls them in.

## Clarifications

### Session 2026-12-05

- Q: When the opened folder's own page shows, what in the sidebar says Ken is at the top? →
  A: A row for the opened folder above the tree, highlighted while its page shows; the tree
  below it is not indented under it (option A2). Ken: "the top of the window overall needs
  attention, this is part of it": the row is designed with the title bar and toolbar (User
  Story 2), not on its own. Superseded 2026-12-08 in the live review: the folder's name is the
  sidebar's section heading, as Mail's account is, with the whole tree indented under it, so
  icons shrink at the same depth as Mail's; the heading is never highlighted, and clicking
  it shows the folder's page (FR-003).
- Q: When a file is selected, how does the window's title show the file and its folder? →
  A: One line, the path from the opened folder down to the file, file last:
  `Notes › engineering › apple-hig › sidebars` (mockup option D). Ken: "The file is selected
  in the sidebar, that should be enough"; D "feels better as a start", so the live review can
  still change it. Mockup: `docs/mockups/window-top.html`.
- Q: Does every file share one icon, or does each kind get its own? → A: Each kind gets its
  own Apple system symbol (the one-color line icons of Finder's and Mail's sidebars), in the
  accent color like the folders: note, table, image, PDF, and so on, with a plain page for any
  kind not on the list. Finder's full-color file icons were compared at sidebar size and
  turned down: they shrink to near-identical gray pages, and an app that claims a kind (Firefox
  on `.json`) puts its own icon there. Kinds that share a symbol are fine.
- Q: Do file names show their extensions? → A: Always, in the sidebar and the title, whatever
  Finder's setting says (a starting point). A title too long to fit shortens with an ellipsis
  in the middle. **Revised 2026-12-21**: AppKit shortens a title at the end, and that stays:
  "I want appkit as-is period, I don't want to hack it." The file selected in the sidebar fills
  the name back in.
- Q: Is the sidebar glass, or painted the page's color? → A: Glass tinted with the page's
  color. On a white page plain glass and page-colored barely differ; on a tinted page (Paper,
  Sepia, Slate) plain glass clashes and a page-colored sidebar loses the glass. Seen in a
  throwaway demo app with six page colors and a tint slider. **Revised 2026-12-08** at the first
  live look: a wash over the glass "just looks like a lighter version of the main window color",
  and it hid the system's Liquid Glass setting. Finder's sidebar doesn't change with that
  setting either. Plain system glass, as Finder's; glass that takes the page's color is #78.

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
2. **Given** any accent color, **When** the sidebar shows, **Then** its folder icons are that
   color, as Mail's are, and follow a change without a relaunch; each file shows its kind's
   symbol in the same color.
3. **Given** the opened folder's own page is showing, **When** Ken looks at the sidebar,
   **Then** no row is highlighted and the folder's name heads the tree as Mail's account does;
   clicking that heading from anywhere brings the folder's page back.
4. **Given** Finder's "Show all filename extensions" is off, **When** the sidebar lists
   `plan.md`, **Then** it still reads `plan.md`.
5. **Given** a symlinked item, **When** it shows with colored icons, **Then** its link badge
   reads clearly on them, selected or not, light and dark (#28 revisited).

---

### User Story 2 - The window says where Ken is (Priority: P1)

The title tells Ken what he's reading, and the window's top edge looks like Finder's, Mail's
and Notes'. The top of the window is one design: title, toolbar, and the sidebar's folder row
(Ken, 2026-12-05: "the top of the window overall needs attention").

**Why this priority**: today the title says "Notes" whatever is on the page; telling windows
and documents apart depends on it.

**Independent Test**: select a file, a subfolder and nothing; read the title each time; put the
window beside Mail and Notes and compare the top edge.

**Acceptance Scenarios**:

1. **Given** `engineering/apple-hig/sidebars.md` is selected in `~/Notes`, **When** Ken looks
   at the title, **Then** it reads `Notes › engineering › apple-hig › sidebars.md`, one line.
2. **Given** nothing is selected, **When** the folder's page shows, **Then** the title names
   the folder.
3. **Given** the window beside Finder, Mail and Notes, **When** Ken compares the line where the
   toolbar meets the content, **Then** Viewmaster's matches theirs.

---

### User Story 3 - Settings and relaunch feel finished (Priority: P3)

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

- Two kinds that share a symbol (`plan.csv`, `plan.xlsx`): the icons look alike and the
  extensions tell them apart (Ken, 2026-12-05: "not worried about overlap in symbols").
- A kind not on Viewmaster's list (`design.sketch`): a plain page.
- Accent color "Multicolor": sidebar icons take Viewmaster's own accent color (FR-017), as
  Mail's take Mail's.
- A folder that can't be read, or a link back to a parent: its padlock or U-turn marker still
  reads against colored icons.
- Relaunch when the note has since shrunk or was deleted: no error; the page shows from the top,
  or the folder's page.
- A path too long for the title: AppKit shortens it at the end, untouched (Ken, 2026-12-21).
- The 13" Air: nothing in the toolbar or sidebar clips or overlaps at the window's minimum
  size.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Sidebar rows, text and icons MUST follow System Settings > Appearance > Sidebar
  icon size, as Mail's do (HIG *Sidebars*).
- **FR-002**: Sidebar icons MUST be Apple's system symbols in the accent color, following a
  change live (HIG *Sidebars*: "By default, sidebar icons use your app's accent color").
  Folders get the folder symbol; each file gets its kind's symbol, and a kind not on
  Viewmaster's list gets a plain page. The icon never depends on which apps are installed.
- **FR-003**: The sidebar MUST always show where Ken is (HIG *Split views*: "persistently
  highlight the current selection"). The opened folder's name is the sidebar's section heading,
  as an account is in Mail, with the whole tree under it: dim gray, bold, the names' size, its
  left edge at the chevrons'. It has no chevron and is never highlighted; clicking it shows the
  folder's page, and while that page shows nothing is highlighted (Ken, 2026-12-08: "keep the
  click"; with the tree under the heading, icons shrink at the same depth as Mail's). It scrolls
  with the tree, never pinned (Ken, 2026-12-21: "because it is fixed, it looks odd"). Its look
  is designed together with the title bar and toolbar (FR-007, FR-008).
- **FR-004**: A folder's chevron MUST sit at the leading edge, before its icon, as Mail's do.
  Clicking the chevron opens or closes the folder in the sidebar without changing the page;
  clicking the folder's name still shows its page and opens it in the sidebar, as today (Ken,
  2026-12-05).
- **FR-005**: File names MUST always show their extensions, in the sidebar and the title,
  whatever Finder's "Show all filename extensions" says (Ken, 2026-12-05: "always show them.
  that is my starting point"; the HIG *File management* default of hiding them is not taken).
- **FR-006**: The link badge, padlock and U-turn markers MUST read clearly on accent-colored
  symbols, selected or not, light and dark.
- **FR-007**: The window title MUST be the path from the opened folder to what's showing, one
  line, separated by `›`, ending with the selected file or folder; with nothing
  selected, just the folder's name (HIG *Toolbars*). Names keep their extensions (FR-005).
- **FR-008**: Where the toolbar meets the content MUST match Finder, Mail and Notes (HIG
  *Toolbars*: "Reduce the use of toolbar backgrounds").
- **FR-010**: Settings MUST be a form: labels leading, controls trailing, grouped.
- **FR-011**: A relaunch MUST restore each open note's scroll position (HIG *Launching*).
- **FR-018**: The sidebar MUST be the system's glass, as Finder's is (#38). Tinted with the
  page's color was the choice on 2026-12-05; a wash over the glass didn't work live, so it's
  plain glass for now and page-colored glass is #78 (Ken, 2026-12-08).
- **FR-015**: A new folder window MUST open offset from the one before it, as Finder's do, never
  exactly on top of it (backlog "New windows don't cascade", pulled in by Ken, 2026-12-05).
- **FR-016**: Settings' folder chooser MUST open as a sheet on the Settings window, so it blocks
  only Settings, not the whole app (backlog "Settings' folder chooser is app-modal", pulled in
  by Ken, 2026-12-05).
- **FR-017**: Viewmaster MUST declare its own accent color, used for the sidebar's icons when
  the system accent color is Multicolor (Ken, 2026-12-05: "probably pick vw's color"; which
  color is his call in the live review).
- **FR-013**: Everything above MUST hold in light and dark, on the 2560×1080 ultrawide, the 13"
  Air and the 16" MacBook Pro.
- **FR-014**: The app MUST still write nothing into the viewed folder; restoring scroll
  positions keeps them in the app's own settings.

### Key Entities

- **Sidebar row**: an item's icon, name with its extension, markers (link, padlock,
  U-turn) and highlight.
- **Folder row**: the opened folder itself, as the section heading the tree sits under;
  never highlighted. Clicking it clears the selection, and the folder's page shows.
- **Window title**: what's showing, and where it is.
- **Restored place**: per open note, how far down it was scrolled.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Side by side with Mail, at each of the three Sidebar icon sizes, Viewmaster's row
  height and icon size match Mail's to the point.
- **SC-002**: Changing the accent color shows in an open window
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
- The sidebar doesn't collapse on its own when the window narrows: Ken leans toward panels
  keeping their size (#39), so the HIG's suggestion to auto-collapse isn't taken.
- Window tabs (#36) and File > Open… (#37) stay as they are; both remain open questions.