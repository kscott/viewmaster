# Feature Specification: Text files

**Feature Branch**: `issue-57`

**Created**: 2026-12-26

**Status**: Draft

**Input**: Issues #57 and #56, milestone "Self-hosted". Ken, 2026-12-26: "I want additional file types
rendering before we declare self-hosting"; "base text size on other text documents is small. We need to
figure out how to make md not look completely different from other text types".

## Scope

**In:** every text file shows as a page in the notes' look: code, configuration, scripts, plain text, and
CSV and TSV as tables. SVG shows as a picture.

**Out:** HTML files, which show as the page they make in a feature of their own right after this one (#112)
and say "No preview available" until then; files that aren't text, which go to Quick Look (#59); a PDF viewer of our own (#58); spreadsheets
(#110); hidden files (#54); switching themes (#61).

## Clarifications

### Session 2026-12-26

Settled by Ken while looking at a throwaway trial:

- Q: Who draws text files? → A: Viewmaster, as pages in the notes' look. Quick Look drew them small, plain,
  and CSVs on white in dark mode. Of the trial: "current build looks better".
- Q: How big is code? → A: 14 points, beside the notes' 16: "current size is ok".
- Q: Long lines of code? → A: "long code lines side scroll".
- Q: How do CSVs look? → A: "csv (or xlsx?) files should render the same style as markdown tables".
- Q: A file with no extension? → A: known names first, then a `#!` first line, then shell for the rest.

After reading the first draft:

- Q: Does plain text wrap? → A: "yes, plain text wraps." Only code scrolls sideways.
- Q: Does HTML show its source? → A: No, the page it makes: "this is a viewer, not editor. showing html
  source is rarely the right answer. We might need a command to switch between the two."
- Q: SVG? → A: "svg as image, for same reason."
- Q: What counts as very large? → A: no fixed size: "go by the wait, and bias toward a spinner or other
  notification while the file is loading/rendering".
- Q: How does he switch to the source? → A: View > Show Source (⌥⌘U, as in Safari), for HTML and SVG, and
  "markdown too".
- Q: Do an HTML page's scripts run, as in a browser? → A: "I think yes on scripts in html". Every mockup in
  `docs/mockups/` needs its script to work.

After the survey:

- Q: Is HTML part of this feature? → A: "html as its own step is fine." What he settled about it is on #112.
- Q: How long does Show Source last? → A: "do what makes sense". Claude's choice: until he goes to another
  file. It isn't a stop for Back, and a relaunch shows the page again. It works on a folder's README too.
- Q: Where does a link to a code, text or CSV file open? → A: in Viewmaster: "bias to viewmaster capabilities".
  This replaces spec 006's rule that a link to anything but a note opens in its own app.

With the plan ("sounds fine", to the limits and choices it lists):

- The spinner waits half a second, so a file that shows quickly never flashes one.
- Colors are given up when they'd take more than about 5 seconds, a table past 500,000 cells, and a note's page
  past 2 MB. The file then shows as plain text, a note as its source, and a line at the top says why. Past 100 MB
  the window says the file is too big. Ken judges the timings in the live review.
- A note's source wraps. An SVG shows at its own size, smaller if the window is.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Read code (Priority: P1)

Ken is going through a project. He clicks a Swift file, then a script, then a settings file, and reads each
as comfortably as the notes beside them.

**Why this priority**: most of the files in a software project are code. Without it, Viewmaster can't be
where he reads one.

**Independent Test**: open this project's own folder and click through its code, scripts and settings.

**Acceptance Scenarios**:

1. **Given** a project is open, **When** Ken clicks a code file, **Then** it shows highlighted for its
   language, on the page's own color with the notes' margins and no box around it.
2. **Given** a note is showing, **When** he clicks a code file and then the note again, **Then** nothing but
   the text itself looks like a different app: same background, margins and title bar.
3. **Given** a line longer than the window, **When** he scrolls sideways, **Then** he can read to its end from
   wherever he is in the file.
4. **Given** a code file is showing, **When** the Mac switches between light and dark, **Then** the page and
   its colors follow.
5. **Given** a script with no extension, **When** he clicks it, **Then** it's highlighted as what it is.
6. **Given** JSON squeezed onto one line, **When** he clicks it, **Then** it shows spread out and indented, and
   the file on disk is unchanged.

---

### User Story 2 - Everything he can do in a note (Priority: P2)

He finds a word, makes the text bigger, goes back, and watches a file change as he works on it.

**Why this priority**: a page that looks the same has to act the same, or he has to remember which is which.

**Independent Test**: in a code file, use Find, the text size commands and Back, and save a change to the file
from an editor.

**Acceptance Scenarios**:

1. **Given** a code file is showing, **When** he presses ⌘F and types, **Then** matches highlight and step as
   in a note.
2. **Given** a code file or a table, **When** he presses ⌘+, ⌘− or ⌘0, **Then** its text changes size as a
   note's does.
3. **Given** he scrolled down a code file, **When** the file is saved in an editor, **Then** the page updates
   and stays where he was.
4. **Given** he went from a code file to a note, **When** he presses ⌘[, **Then** he's back at his place in
   the code.
5. **Given** File > Open… or `open -a Viewmaster`, **When** he picks or hands over a text file, **Then** it
   opens by the same rule as a note.
6. **Given** a note links to a code file or a script, **When** he clicks the link, **Then** it shows in
   Viewmaster, and ⌘[ takes him back to the note.

---

### User Story 3 - Read a table (Priority: P3)

He clicks a CSV and reads it as a table, like the ones in his notes.

**Why this priority**: fewer of them in software projects, but the trial showed it's a small step from the
rest.

**Independent Test**: click the CSVs in a folder of notes.

**Acceptance Scenarios**:

1. **Given** a CSV or TSV, **When** he clicks it, **Then** it shows as a table styled as a Markdown table is,
   its first row as the header.
2. **Given** a value with a comma, a quotation mark or a line break inside quotation marks, **When** the table
   shows, **Then** it's one cell with that text.
3. **Given** a table wider than the window, **When** he scrolls sideways, **Then** he can reach every column.

---

### User Story 4 - See the picture, or the source (Priority: P3)

He clicks the app icon and sees the icon, not the code behind it. Now and then he wants the code.

**Why this priority**: this is a viewer. The source is rarely what he wants, but sometimes it is.

**Independent Test**: click the app icon's SVG, then a note, and choose View > Show Source on each.

**Acceptance Scenarios**:

1. **Given** an SVG file, **When** he clicks it, **Then** the picture shows, fitted to the window.
2. **Given** an SVG or a note, **When** he chooses View > Show Source, **Then** its highlighted source shows, and
   choosing it again brings the picture or page back.
3. **Given** a note's source is showing, **When** he goes to another file and back, **Then** the note shows as a
   page.

---

### Edge Cases

- A file so big it takes seconds: a spinner shows until the page does, and clicking another file shows that one
  right away.
- An empty file: the window says it's empty rather than showing a blank page.
- A file whose name says text but whose contents aren't: it's treated as not text.
- Text that isn't UTF-8: the window says so, as it does for a note today.
- A language the highlighter doesn't know: plain text, in the same look.
- JSON that isn't valid: shown as it is in the file.
- HTML or script inside a code file or a CSV cell: shown as characters, never run.
- Rows of different lengths in a CSV: short rows get empty cells; nothing is dropped.
- A script is only ever shown. Clicking it never runs it.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Selecting a text file MUST show it as a page with the notes' background, margins, and light and
  dark modes.
- **FR-002**: Code, configuration and script files MUST be syntax highlighted straight on the page, with no
  box, at 14 points where a note's text is 16.
- **FR-003**: A line of code longer than the window MUST NOT wrap. Scrolling sideways MUST reach its end from
  anywhere in the file, without first going to the bottom.
- **FR-004**: The language MUST come from the file's extension. The kinds found in software projects that show
  "No preview available" today, such as `.plist`, MUST be covered. Plain text MUST wrap to the window.
- **FR-005**: A file with no extension MUST go by, in order: its name, when it's a known one (`Makefile` and
  `Brewfile` in their own languages; `LICENSE`, `README` and the like as plain text); its first line, when that
  starts with `#!`; otherwise as a shell script. The language MUST NOT be guessed from the contents.
- **FR-006**: JSON on one line MUST be shown spread out and indented.
- **FR-007**: CSV and TSV files MUST show as tables in the same style as a Markdown table, the first row as the
  header, so that a theme changes both together.
- **FR-008**: Find, text size, Back and Forward, live update and the remembered place MUST work in every text
  file as they do in a note.
- **FR-009**: File > Open…, and files handed in from Finder, the Dock or the command line, MUST take every kind
  of file this feature shows, by the rule for notes (#106).
- **FR-017**: A link to any file Viewmaster can show MUST show it in Viewmaster, by the rule for notes: in the
  same window inside the open folder, in a new one outside it. A script MUST be shown as text, never run. A link
  to anything else MUST do what it does today: open in its own app, or show in Finder when it would run.
- **FR-010**: What a code file, plain text or a table contains MUST be shown as text and never run or loaded.
- **FR-014**: An SVG file MUST show as its picture, fitted to the window.
- **FR-016**: View > Show Source (⌥⌘U) MUST switch an SVG file or a note to its highlighted source, looking as
  any code file does, and back. It MUST be dimmed for anything else. Every file opens as what it makes, not as
  its source, and goes back to that when he goes to another file.
- **FR-011**: Nothing MUST be written to any file or to the folder being viewed (constitution II).
- **FR-012**: A file that can't be shown MUST say so in the window, by name and with the reason.
- **FR-013**: While a file takes noticeably long to load or draw, the window MUST show that it's working on it.
  The rest of the window MUST keep working meanwhile: he can pick another file, and the slow one is dropped.
  This goes for notes too.
- **FR-015**: A very large file MUST still open, falling back to plain text (`docs/spec.md`) by how long it would
  take. The limits are under Clarifications.

### Key Entities

- **Text file**: a file whose contents are text, with the language it's highlighted as, or none.
- **Table**: a CSV's or TSV's rows and cells, the first row its header.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every text file in this project's own folder shows as a page, HTML aside: none says "No preview
  available".
- **SC-002**: Every script in `scripts/` is highlighted as its own language.
- **SC-003**: A code file of ordinary size shows as fast as a note does when clicked.
- **SC-004**: Ken reads this feature's plan, tasks and code in Viewmaster, without opening another app to read.
- **SC-005**: Ken reviews it live and says it's what he wants.

## Assumptions

- Code uses the highlight colors that code blocks in notes already have, light and dark.
- Tables show every row up to the size limit, with no sorting or filtering: Viewmaster is a viewer.
- Line numbers aren't part of this. Ken hasn't asked for them.
- 16 and 14 points are the normal size. ⌘+ and ⌘− change both in proportion.
