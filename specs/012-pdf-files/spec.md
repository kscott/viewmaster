# Feature Specification: PDF files

**Feature Branch**: `issue-58`

**Created**: 2027-01-01

**Status**: Draft

**Input**: Issue #58, milestone "Self-hosted". "PDFs use the Mac's own PDF viewer. The same one Preview uses: scroll,
zoom, find, text selection, page thumbnails."

## Scope

**In:** a PDF shows in the window, in the Mac's own PDF viewer, and works with everything the window already does:
find, zoom, links, Back and Forward, live update.

**Out:** changing a PDF in any way (marking it up, signing it, saving a filled-in form, moving pages); printing, which
Viewmaster doesn't have yet; PDF details in the status bar (#100); every other kind of file (#59).

## Clarifications

### Settled before the spec

- PDFs use the Mac's own PDF viewer, the one Preview uses (`docs/spec.md`).
- Pinching, the menu and the toolbar buttons all drive the same zoom (Ken, 2026-12-27). Pinching on notes, pictures
  and HTML pages is #125, in the UI polish step. The Mac's PDF viewer already has it, so a PDF has it from the start.

### Session 2027-01-01

- Q: When do page thumbnails show? → A: Hidden until asked. A View menu command shows or hides them, and the window
  remembers the choice.
- Q: What size does a PDF open at? → A: The page fills the width of the pane.
- Q: What color are the pages in dark mode? → A: The pale tint used behind pictures and HTML pages.

In the live review (Ken, 2027-01-01: "show thumbnails should probably reset on a new page, shouldn't it?"):

- The thumbnails belong to the PDF, as its zoom does. Another file starts without them. This replaces the window
  remembering the choice.
- The dark tint colors only bare paper. Pictures on a page keep their own colors (Ken: "that seems wrong", of the
  tint laid over them).

After the survey (Ken, 2027-01-01: "continue"):

- A link to `report.pdf#page=3` goes to that page, as in a browser.
- Pointing at a link to a page in the same PDF shows "Page 12" in the status bar.
- The thumbnails are tinted in dark mode as the pages are, and the strip's width is fixed.
- Find matches words split across two lines, as in a note. A match doesn't cross from one page to the next.
- A password is kept in memory until he quits, so saving the file again or going Back doesn't ask twice.
- A PDF that forbids copying stays that way, as in Preview. A PDF's own Print button does nothing (#73).
- A PDF caught half-written keeps the last good version for a few seconds, then says it can't be shown.
- A PDF over 100 MB says it's too big, as any other file does.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Read a PDF (Priority: P1)

Ken is going through his notes and clicks a PDF kept beside them. He sees it and scrolls through its pages.

**Why this priority**: today the window says "No preview available", so he has to open Preview.

**Independent Test**: click through the PDFs in `~/Notes`, which run from a single page to more than a hundred.

**Acceptance Scenarios**:

1. **Given** a folder is open, **When** he clicks a PDF, **Then** its first page shows, as wide as the pane.
2. **Given** a PDF with many pages, **When** he scrolls, **Then** the pages run one after another.
3. **Given** a PDF at the size it opened at, **When** he resizes the window or hides the sidebar, **Then** the page
   still fills the width.
4. **Given** a PDF with text, **When** he drags over some and presses ⌘C, **Then** that text is copied.
5. **Given** dark mode, **When** a PDF shows, **Then** its pages are on the pale tint, with dark around them.

---

### User Story 2 - Find and zoom (Priority: P1)

He looks for a word in a long report, then makes the page bigger to read the small print.

**Why this priority**: a long PDF is hard to use without them, and ⌘F and ⌘+ already work on everything else.

**Independent Test**: in a long PDF use ⌘F, ⌘G, ⌘+, ⌘−, ⌘0, ⌘9, the toolbar's magnifying glasses and a pinch.

**Acceptance Scenarios**:

1. **Given** a PDF is showing, **When** he presses ⌘F and types, **Then** the matches are highlighted and counted in
   Viewmaster's own find bar, and the page moves to the first.
2. **Given** a PDF at any size, **When** he presses ⌘+ or ⌘−, or clicks a magnifying glass, **Then** it steps larger
   or smaller, keeping the middle of what he was looking at in view.
3. **Given** a PDF he has pinched larger, **When** he presses ⌘−, **Then** it steps down from the size the pinch left.
4. **Given** a PDF at any size, **When** he presses ⌘9, **Then** the page fills the width again; **When** he presses
   ⌘0, **Then** it's at the size it would print.

---

### User Story 3 - Get around by page (Priority: P2)

He wants a page he remembers by its look, somewhere in the middle of a long PDF.

**Why this priority**: thumbnails were asked for, but reading, finding and zooming come first.

**Independent Test**: show the thumbnails on a long PDF, click one, hide them, and relaunch.

**Acceptance Scenarios**:

1. **Given** a PDF is showing, **When** he chooses the View menu's command for thumbnails, **Then** a strip of them
   shows at the left of the PDF, beside the sidebar.
2. **Given** the strip is showing, **When** he clicks a thumbnail, **Then** the PDF goes to that page.
3. **Given** the strip is showing, **When** he scrolls the PDF, **Then** the strip marks the page he's on.
4. **Given** the strip is showing, **When** he picks another PDF, **Then** that one has no strip; **When** he goes Back,
   or quits and opens Viewmaster again, **Then** the first PDF still has it.
5. **Given** a note is showing, **When** he opens the View menu, **Then** the command is dimmed.

---

### User Story 4 - Everything else a page does (Priority: P2)

He follows a link from a note to a PDF, goes back, and returns to the page he was on.

**Why this priority**: a PDF is one more thing the window shows, so the window should act the same.

**Independent Test**: link to a PDF from a note, click it, scroll, go back and forward, then replace the file on disk.

**Acceptance Scenarios**:

1. **Given** a note links to a PDF, **When** he clicks the link, **Then** the PDF shows in Viewmaster, ⌘[ takes him
   back to his place in the note, and ⌘] to his place in the PDF.
2. **Given** a PDF is showing, **When** the file is saved again, **Then** the new version shows at the place he was.
3. **Given** a PDF with a link in it, **When** he clicks it, **Then** a link to another page goes there, and any
   other follows the same rules as a note's.
4. **Given** File > Open… or `open -a Viewmaster`, **When** he picks or hands over a PDF, **Then** it opens by the
   same rule as a note.

---

### Edge Cases

- A PDF with a password: it asks for it in the window. A wrong one says so and asks again.
- A file named as a PDF whose contents aren't one, or a damaged PDF: the window names it and says it can't be shown.
- An empty file: the window says it's empty.
- A scanned PDF with no text in it: find says there are no matches.
- A PDF with pages of different sizes, or turned sideways: each shows the way up it was made, and the widest fills
  the width.
- A PDF replaced by a shorter one while he's past its new end: it shows the last page.
- A PDF being written by another app as he looks at it: the last good version stays for a few seconds while the new
  one can't be read, then the window says it can't be shown.
- A PDF over 100 MB: the window says it's too big.
- A PDF with a form: he can't change it.
- A PDF iCloud hasn't downloaded yet: it downloads, then shows.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Selecting a PDF MUST show it in the Mac's own PDF viewer, its pages one after another.
- **FR-002**: A PDF MUST open with its page filling the width of the pane, and keep filling it as the pane changes,
  until he zooms.
- **FR-003**: Text in a PDF MUST be selectable and copyable, unless the PDF forbids copying.
- **FR-004**: The area around the pages MUST follow light and dark mode. In dark mode the pages MUST sit on the pale
  tint used behind pictures (spec 008), and what's drawn on them MUST keep its own colors; in light mode they're as
  they were made. The thumbnails are tinted whole.
- **FR-005**: Find MUST use the same bar, options, count and highlights as in a note, and the same rule for straight
  and curly quotation marks. A match MAY run from one line to the next, but not from one page to the next.
- **FR-006**: ⌘+, ⌘−, the toolbar buttons and pinching MUST all change one zoom. ⌘0 MUST show the size it would print,
  and ⌘9 MUST make the page fill the width.
- **FR-007**: The zoom MUST belong to that PDF in that window: another file starts at its normal size, and Back or a
  relaunch returns the PDF at the size and place he left.
- **FR-008**: The View menu MUST have a command that shows and hides page thumbnails, dimmed when no PDF is showing.
  They MUST be hidden when a PDF is first shown, and Back or a relaunch MUST return the PDF with them as he left them.
- **FR-009**: Clicking a thumbnail MUST go to its page, and the strip MUST mark the page he's on. The strip's
  width is fixed.
- **FR-010**: A link inside a PDF to one of its own pages MUST go there, and count for Back and Forward as a jump to a
  heading does. Any other link MUST follow the rules a note's links do, and the status bar MUST show where it goes:
  "Page 12" for one of its own pages. A link from elsewhere that names a page (`report.pdf#page=3`) MUST open there.
- **FR-011**: Live update, Back and Forward, File > Open…, and files handed in from Finder, the Dock or the command
  line MUST work for a PDF as they do for a note, each keeping his place.
- **FR-012**: A PDF with a password MUST ask for it in the window. It MUST be kept only in memory, until he quits, and
  MUST NOT be saved.
- **FR-013**: A PDF MUST NOT be able to run a script or a program, or move the window to another file without a click.
- **FR-014**: View > Show Source MUST be dimmed for a PDF.
- **FR-015**: A PDF that can't be shown MUST say so in the window, by name and with the reason.
- **FR-016**: A large PDF MUST NOT freeze the window. He can pick another file while one loads or is searched.
- **FR-017**: Nothing MUST be written to the PDF or its folder (constitution II).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every PDF in `~/Notes` shows; none says "No preview available".
- **SC-002**: A PDF of a hundred pages shows its first page within a second of the click.
- **SC-003**: Find in a PDF misses nothing Preview finds, but for what the find bar's own options change. It may find more:
  other quotation marks, and words split across lines.
- **SC-004**: After any use of a PDF in Viewmaster, the file is the same, byte for byte.
- **SC-005**: Ken reviews it live, in light and dark, and says it's what he wants.

## Assumptions

Claude's choices, for Ken to confirm or change:

- ⌘9 makes the page fill the width, the way a PDF opens, rather than showing one whole page.
- Pages run in a single column. There's no side-by-side view of two pages.
- A page that paints its own white background, as a scan does, stays white in dark mode.
- The thumbnails are for PDFs only. An outline of a PDF's chapters waits for the outline step (#42).
- A password is asked for again after a relaunch.
- Finder offers Viewmaster under Open With for PDFs, never as the default, as it does for notes.
