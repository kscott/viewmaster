# Feature Specification: HTML files

**Feature Branch**: `issue-112`

**Created**: 2026-12-30

**Status**: Draft

**Input**: Issue #112, milestone "Self-hosted". Ken, 2026-12-26: "this is a viewer, not editor. showing html
source is rarely the right answer."

## Scope

**In:** an HTML file shows as the page it makes, working as it would in a browser, and closed off from Ken's other
files and from the app.

**Out:** browsing the web in Viewmaster; changing an HTML file; HTML written inside a note, which Apex renders;
PDFs (#58); web archives and other saved-page formats.

## Clarifications

### Settled before the spec, 2026-12-26 and 2026-12-27

- An HTML file shows the page it makes, not its source.
- Its scripts run: "I think yes on scripts in html".
- "limit html seems appropriate": it can show pictures and styles from disk, but its scripts can't read other files
  or reach the app.
- "html acts like a browser": what it loads from the web loads, and ⌘+ zooms the whole page, pictures included.
- View > Show Source (⌥⌘U) switches it to its highlighted source, as for an SVG or a note.
- Pinching zooms the whole page, the same zoom as ⌘+ and the toolbar buttons (#125, #120). It's built in #125,
  for every kind of page at once, after this milestone.

### Session 2026-12-30

- Q: What shows for a folder that has an `index.html` but no `README.md` or `index.md`? → A: The `index.html` page.
- Q: What is behind a page that sets no background of its own, in dark mode? → A: The pale tint used behind
  pictures, not white.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See the page (Priority: P1)

Ken is going through a project and clicks one of its HTML mockups. He sees the mockup and can click around in it.

**Why this priority**: today the window says "No preview available", so he has to open a browser.

**Independent Test**: click through the files in `docs/mockups/` and use their controls.

**Acceptance Scenarios**:

1. **Given** a folder is open, **When** he clicks an HTML file, **Then** the page it makes shows, in its own
   colors, fonts and layout, with nothing of Viewmaster's look added.
2. **Given** a page with buttons run by its script, **When** he clicks them, **Then** they work.
3. **Given** a page that uses pictures and styles stored beside it, **When** it shows, **Then** they show.
4. **Given** a page that loads something from the web, **When** it shows, **Then** that loads too.

---

### User Story 2 - A page can't pry (Priority: P1)

He opens an HTML file someone else made. Whatever its script tries, it can't get at his notes.

**Why this priority**: scripts run and the web is reachable, so without this a page could read a private file and
send it away. The first story can't ship without it.

**Independent Test**: open a page whose script tries to read a file beside it, a file elsewhere in his home folder,
and the app itself, and shows what it got.

**Acceptance Scenarios**:

1. **Given** a page whose script tries to read another file on the Mac, **When** it runs, **Then** it gets nothing.
2. **Given** a page whose script tries to control Viewmaster, **When** it runs, **Then** nothing happens: the
   selection, the zoom, the sidebar and what's saved stay as they were.
3. **Given** a page that tries to send the window to another address by itself, **When** it runs, **Then** the
   window stays on the file he picked.

---

### User Story 3 - Everything else a page does (Priority: P2)

He searches a long HTML report, makes it bigger, follows a link in it and comes back.

**Why this priority**: an HTML file is one more thing the window shows, so the window should act the same.

**Independent Test**: with an HTML report showing, use ⌘F, ⌘+, ⌥⌘U, a link and ⌘[, then save the file from
an editor.

**Acceptance Scenarios**:

1. **Given** a page is showing, **When** he presses ⌘F and types, **Then** matches are found, counted and
   highlighted as in a note.
2. **Given** a page is showing, **When** he presses ⌘+, **Then** all of it zooms, pictures included, and
   ⌘0 puts it back.
3. **Given** a page is showing, **When** he chooses Show Source, **Then** its highlighted source shows, and
   choosing it again brings the page back.
4. **Given** a page links to a note in the open folder, **When** he clicks the link, **Then** the note shows in the
   same window, and ⌘[ takes him back to his place in the page.
5. **Given** a page links to the web, **When** he clicks the link, **Then** it opens in his browser.
6. **Given** a page is showing, **When** the file is saved again, **Then** the new page shows at the place he was.
7. **Given** a folder with an `index.html` and no `README.md` or `index.md`, **When** he clicks the folder,
   **Then** that page shows.
8. **Given** dark mode and a page with no background of its own, **When** it shows, **Then** it's on the pale tint
   and its dark text can be read.

---

### Edge Cases

- An empty HTML file: the window says it's empty.
- A piece of HTML with no `<html>` or `<head>`: it shows, as in a browser.
- A picture or style that's missing, or a web address that can't be reached: the rest of the page shows.
- A script that never finishes: the window still works, and he can pick another file.
- A page that brings down its own web process: the window says so, by name, not a blank page.
- A page that opens a message box: it shows on that window, as in a browser, and never blocks other windows.
- A page that asks for the camera, the microphone or his location: refused without asking.
- A page that opens a new window or starts a download by itself: nothing happens.
- A file in an older text encoding: it reads right when the page names its encoding.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Selecting an `.html`, `.htm` or `.xhtml` file MUST show the page it makes, with none of Viewmaster's
  theme, margins or fonts applied to it.
- **FR-002**: The page's own scripts MUST run, whether written in the file or stored beside it.
- **FR-003**: Pictures, styles, fonts, scripts and anything else the page names MUST load, from disk and from any web
  address, `http:` as well as `https:` (Ken, 2026-12-30: "all that should be allowed if it exists"). What isn't there
  is left out, as in a browser.
- **FR-004**: A page's scripts MUST NOT be able to read the contents of any other file on the Mac. Known limit, as in
  Safari: a page that shows a picture from disk can tell that it's there and its dimensions.
- **FR-005**: A page MUST NOT be able to reach the app: not its commands, its settings, its saved state or another
  window's page.
- **FR-006**: Only a click MUST take the window to another file. A page MUST NOT move the window by itself.
- **FR-007**: Links MUST follow the rules a note's links do: a file Viewmaster shows opens in Viewmaster, the web
  opens in the browser, an app or program is shown in Finder and never run, and a link to nothing says so in the
  status bar.
- **FR-008**: The status bar MUST show where a link he points at goes, as in a note.
- **FR-009**: Find MUST work as it does in a note, with the same bar, options and highlights.
- **FR-010**: ⌘+, ⌘−, ⌘0 and the toolbar buttons MUST zoom the whole page, pictures included. The zoom
  belongs to that file in that window, as text size does to a note.
- **FR-011**: View > Show Source MUST switch between the page and its highlighted source.
- **FR-012**: Live update, Back and Forward, File > Open…, and files handed in from Finder, the Dock or the command
  line MUST work for an HTML file as they do for a note, each keeping his place.
- **FR-013**: With light and dark mode, a page MUST be told which is on, so one that has both follows the Mac.
  One that sets no background of its own MUST sit on white in light mode, and in dark mode on the pale tint used
  behind pictures (spec 008).
- **FR-014**: A folder that holds an `index.html`, and no `README.md` or `index.md`, MUST show that page as the
  folder's page. With either of those, the note comes first, as now.
- **FR-015**: A page that can't be shown MUST say so in the window, by name and with the reason.
- **FR-016**: A slow or stuck page MUST NOT freeze the window. He can pick another file at any time.
- **FR-017**: Nothing MUST be written to the file or its folder (constitution II).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every mockup in `docs/mockups/` shows and works as it does in Safari, but for the tint behind it in dark mode.
- **SC-002**: A page built to read other files and reach the app gets nothing, every way it tries.
- **SC-003**: A mockup shows within a second of the click.
- **SC-004**: Ken reviews it live, in light and dark, and says it's what he wants.

## Assumptions

Claude's choices, for Ken to confirm or change:

- A script stored in its own file beside the page runs, as in a browser. What it can't do is read a file as data.
- What a page saves for itself, such as a remembered tab, is forgotten when Viewmaster quits.
- After a live update the page starts over: his place is kept, but not what he had clicked or typed in it.
- Finder offers Viewmaster under Open With for HTML files, never as the default, as it does for notes.
- Printing isn't part of this; Viewmaster has no printing yet.
