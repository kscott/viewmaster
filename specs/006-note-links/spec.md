# Feature Specification: Links between notes

**Feature Branch**: `issue-40`

**Created**: 2026-12-25

**Status**: Built, waiting for Ken's live review

**Input**: Issue #40, milestone "Links between notes": "Follow relative links and [[wikilinks]] inside
the app? Back and forward like a browser? Leaning: it depends on the linked item. Some links select it
in the sidebar and show it; others open it in its default app. Links do nothing today."

## Scope

**In:** clicking a link in a note that leads to another note, a folder or any other file on disk; Back
and Forward.

**Out:** `[[wikilinks]]` (Ken's Notes hold two; they get an issue of their own); showing other kinds of
files in the main pane (#56–#59); a list of what links to a note. Web, email, heading and footnote
links already work and stay as they are.

## Clarifications

### Session 2026-12-25

- Q: What does a link to a file that isn't a note do? → A: Ken: "links to other files open in their
  native app. Clicking a file in the sidebar (pdf for instance) should be rendered to the best of our
  ability." The sidebar half is #56–#59.
- Q: How does he get back after following a link? → A: Back and Forward, ⌘[ and ⌘], to the note and the
  place he was reading.
- Q: What does Back retrace? → A: everything the window showed, by link or by the sidebar, as in Safari
  and Finder.
- Q: Are there buttons for it? → A: yes, arrows in the toolbar. Ken: "having the back/fwd keyboard implies
  to me that we have back/fwd arrows in the toolbar as well."
- Q: A note outside the open folder? → A: a new window on that note's own folder, with the note showing.
  The current window stays as it is.
- Q: A missing file? → A: the window says which file it couldn't find, and the note he's reading stays.
- Q: A script or an app, where opening means running it? → A: Finder shows it, and nothing runs.
- Q: `[[wikilinks]]`? → A: left out for now.

After the survey:

- Q: How does the window say a file couldn't be found? → A: in a status bar.
- Q: What does the status bar show the rest of the time? → A: the path to what's showing. Ken: "a blend of
  safari and finder then. Finder has a permanent status, and I like it. It can get more room in the
  toolbar, by showing the file path control there." So the bar is always there, below the page; pointing
  at a link shows where it goes, as in Safari; the title bar's title is the name alone. Changed by Ken at the
  live review the same day: the path has a bar of its own (FR-012).
- Q: Can it be hidden? → A: Ken: "status bar could be hidden by menu - lose the functionality if it is
  hidden." Hidden, it says nothing at all: no path, no link, no message.
- Q: Does Back stop at every note he passed holding an arrow key in the sidebar? → A: only where he paused.
- Q: Does Back return from a jump to a heading or footnote in the same note? → A: yes, as in Safari.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Follow a link to another note (Priority: P1)

Ken is reading a note that mentions another one. He clicks the link and reads that note in the same
window.

**Why this priority**: it's the feature. His Notes hold well over a hundred of these links, and they do
nothing today.

**Independent Test**: in a folder with notes linking to each other, across subfolders, click the links.

**Acceptance Scenarios**:

1. **Given** a note links to another in the open folder, **When** Ken clicks the link, **Then** that note
   shows in the same window and is selected in the sidebar.
2. **Given** the linked note is in a subfolder that's closed in the sidebar, **When** he clicks, **Then**
   the sidebar opens down to it, so the selection can be seen.
3. **Given** a link names a heading in the other note, **When** he clicks, **Then** the note shows at that
   heading.
4. **Given** a note links to a folder inside the open one, **When** he clicks, **Then** the folder is
   selected and its page shows, as when he clicks it in the sidebar.
5. **Given** a note links to a note outside the open folder, **When** he clicks, **Then** a new window
   opens on that note's folder with the note showing, and the first window doesn't change.

---

### User Story 2 - Go back (Priority: P2)

He followed a link, or two, and wants to be where he was.

**Why this priority**: links work without it, but each one followed loses his place.

**Independent Test**: scroll partway down a note, follow a link, pick another note in the sidebar, then
go Back twice and Forward twice.

**Acceptance Scenarios**:

1. **Given** he followed a link from partway down a note, **When** he presses ⌘[, **Then** the first note
   shows where he was reading, and is selected in the sidebar.
2. **Given** he went back, **When** he presses ⌘], **Then** he's at the note he came from, at his place
   in it.
3. **Given** he picked a note in the sidebar rather than by a link, **When** he presses ⌘[, **Then** it
   goes back just the same.
4. **Given** he went back and then goes somewhere new, **When** he looks at Forward, **Then** it's dimmed.
5. **Given** nothing to go back or forward to, **When** he looks at the arrow or the menu item, **Then** it's
   dimmed.
6. **Given** he followed a link, **When** he clicks the Back arrow in the title bar, **Then** it does what ⌘[
   does.
7. **Given** he clicked a footnote link, **When** he presses ⌘[, **Then** he's back at the sentence he
   clicked it in.
8. **Given** he held the down arrow past several notes and stopped at one, **When** he presses ⌘[, **Then**
   it goes to the note he was reading before, not to one he passed.
9. **Given** two windows, **When** he goes back in one, **Then** the other doesn't change.

---

### User Story 3 - Links to everything else (Priority: P3)

A note links to a PDF, a spreadsheet, a script, or something that's gone.

**Why this priority**: rarer in his notes, but a click that does nothing is a silent failure.

**Independent Test**: a note with links to a PDF, a script, an app and a missing file; click each.

**Acceptance Scenarios**:

1. **Given** a link to a file that isn't a note, **When** he clicks it, **Then** it opens in its default
   app and Viewmaster keeps showing the note.
2. **Given** a link to an app, or to a file that would run, **When** he clicks it, **Then** Finder shows it
   selected and nothing runs.
3. **Given** a link to a file that doesn't exist, **When** he clicks it, **Then** the status bar says which
   file it couldn't find, and the note stays where he was.
4. **Given** a link of any kind, **When** he points at it, **Then** the status bar says where it goes, and goes
   back to the path when he points away.

---

### User Story 4 - See where he is (Priority: P2)

He followed a few links and wants to know where this note lives.

**Why this priority**: after a link, he didn't choose the place himself, so the window has to tell him.

**Independent Test**: show notes at different depths, double-click a folder in the path, hide and show the
bar.

**Acceptance Scenarios**:

1. **Given** a note is showing, **When** he looks at the bottom of the window, **Then** the path from the
   opened folder to it is there, and the title bar has the note's name.
2. **Given** the path, **When** he double-clicks a folder in it, **Then** that folder is selected and shows.
3. **Given** he chose View > Hide Status Bar, **When** he reads, points at links or clicks a broken one,
   **Then** no bar appears, and it's still hidden after a relaunch.

---

### Edge Cases

- The linked note is hidden (its name, or a folder above it, starts with `.`): it isn't in the sidebar, but
  it still shows.
- Spaces and accents in a file's name, written plainly or as a web address would: the file is found.
- A link to the note that's showing: it goes to the top, or to the heading named. Nothing is reloaded.
- A heading that isn't in the linked note: the note shows from the top.
- A note he'd go back to was deleted or moved: Back says so, as a missing link does.
- A linked file that can't be read: the window says so, as it does today from the sidebar.
- No app opens that kind of file: the window says so.
- The find bar is open when he follows a link: it closes, as it does on any change of note.
- The narrowest window with the find bar open: the arrows, the title and the find bar all still fit.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Clicking a link to a Markdown note in the open folder MUST show it in the same window and
  select it in the sidebar, opening the folders above it.
- **FR-002**: A link that names a heading in another note MUST show that note at the heading.
- **FR-003**: A link to a folder in the open folder MUST do what clicking that folder in the sidebar does
  to the page.
- **FR-004**: A link to a note or folder outside the open folder MUST open a new window: on the note's own
  folder with the note showing, or on the folder itself. The current window MUST NOT change.
- **FR-005**: A link to any other file, inside the open folder or not, MUST open it in its default app.
- **FR-006**: A link to an app or to a file that would run MUST show it in Finder and MUST NOT run it.
- **FR-007**: A link to something that doesn't exist MUST say so in the status bar, naming it, and leave the
  page as it was. So MUST a file no app can open. With the status bar hidden, nothing is said (Ken).
- **FR-008**: Back (⌘[) and Forward (⌘]) MUST move through what this window has shown, whether reached by a
  link or the sidebar, each at the place he was reading. Going somewhere new drops what was forward. A
  jump to a heading or footnote in the same note counts. A note passed in under about a second with the
  arrow keys doesn't.
- **FR-009**: Back and Forward MUST be in the menu bar with their shortcuts, and as arrows in the title bar
  before the title, as in Finder. Both MUST be dimmed when there's nowhere to go.
- **FR-010**: Each window MUST keep its own trail. It starts empty when the window opens.
- **FR-011**: Following a link MUST NOT write anything in the viewed folder (constitution II).
- **FR-012**: A path bar, above the status bar, MUST show the path from the opened folder to what's showing,
  always and at the left (Ken: "I don't want the path info to be hidden/overwritten by the link info"), in
  names alone: no icons (Ken, seeing them: "no folders in the status bar. looks awful"). Both bars cover the bottom of the page, not the sidebar, and the page shows through them as
  through the toolbar (Ken: "path bar/status bar have transparency in finder, like toolbar"), in the toolbar's color ("I want top and bottom bars in vw to be consistent with each other").
  Double-clicking a folder in the path MUST show that folder.
- **FR-013**: Pointing at a link MUST show where it goes in the status bar, centered; at the left, "the link
  content looks like part of the page" (Ken).
- **FR-014**: View > Hide Path Bar / Show Path Bar (⌥⌘P) and Hide Status Bar / Show Status Bar (⌘/) MUST turn
  each bar off and on for every window, remembered across launches.
- **FR-015**: The window's title MUST be the name of what's showing, without its path. This replaces spec
  003's title.

### Key Entities

- **Link target**: what a clicked link leads to: a note, a folder, another file, something that would run, or
  nothing there; inside the open folder or outside it.
- **Trail**: what one window has shown, in order, the place read in each, and where in it he is now.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: No link in a note does nothing when clicked, `[[wikilinks]]` aside.
- **SC-002**: Every link between notes in Ken's own `~/Notes` that names a file that exists reaches it.
- **SC-003**: After following any number of links, he gets back to where he started without the sidebar.
- **SC-004**: A followed link shows its note as fast as clicking it in the sidebar does.
- **SC-005**: Ken reviews it live and says it's what he wants.

## Assumptions

- A note is any file Viewmaster shows as Markdown today.
- Going back to a note shows it at the normal text size: that's the settled rule for moving to another note
  (spec 005).
- The trail isn't kept across a relaunch. The window comes back to the open note and its place, as now.
- A message in the status bar stays until he points at another link or the page changes.
- Links that belong to other apps, such as `tel:`, are handed to the Mac, as mail links are.
- A link outside the open folder always opens a new window, even when another window has that folder open:
  the same folder in two windows is allowed (`docs/spec.md`).
