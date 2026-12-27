# Feature Specification: Image files

**Feature Branch**: `issue-115`

**Created**: 2026-12-27

**Status**: Draft

**Input**: Issue #115, milestone "Self-hosted". Ken, 2026-12-26: "images should be supported, would be nice
to handle light/dark mode."

## Scope

**In:** an image file shows as a picture on Viewmaster's own page, as an SVG does since #57: photos,
screenshots, icons and drawings.

**Out:** changing an image in any way; images inside a note, whose sizing is #97; HTML files (#112); PDFs
(#58); audio, video and everything else that would go to Quick Look (#59).

## Clarifications

### Session 2026-12-27

- Q: Does a picture with a clear background get a light backing in dark mode? → A: Yes, every one, not only the
  mostly dark ones. "to me, light has a tint, not white. either a pale grey or cream type color". By eye, in the
  live review: a barely warm near-white at 90%, so the dark page softens it. "let's start with the 90% option".
- Q: "if an image is shrunk, how do I get the full size?" → A: Zoom, the way Preview does it: ⌘0 for full size,
  ⌘+ and ⌘− to step, ⌘9 to fit it to the window again.

After the survey:

- Q: Does ⌘9 enlarge a picture smaller than the window? → A: Yes: "size to fit makes images bigger. cmd=0 is for
  actual size".
- Q: What is full size on a Retina screen? → A: "do the right thing on retina screens - this should be a solved
  thing". Claude's choice: one image pixel to one screen pixel, so a picture is as sharp as it can be.
- Q: What does ⌘0 do for an SVG? → A: "cmd=0 for an svg (or other image without native info) is same as fit to
  window".
- Photos turn the right way up: "images need to be rotated properly when displayed, assuming exif data includes
  rotation" (FR-003).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See an image (Priority: P1)

Ken is going through a folder with pictures in it: photos of the homelab, ink swatches, an app icon. He clicks
one and sees it.

**Why this priority**: today the window says "No preview available", so he has to open another app.

**Independent Test**: click through the photos in `~/Notes/homelab` and this project's `AppIcon.icns`.

**Acceptance Scenarios**:

1. **Given** a folder is open, **When** he clicks an image file, **Then** the whole picture shows on the page.
2. **Given** a photo larger than the window, **When** it shows, **Then** it's shrunk to fit, its proportions
   kept, and it follows the window as he resizes it.
3. **Given** a picture smaller than the window, **When** it shows, **Then** it's at its own size, not
   stretched.
4. **Given** a photo taken with the phone on its side, **When** it shows, **Then** it's the right way up.

---

### User Story 2 - Light and dark (Priority: P2)

He looks at a picture with the Mac in dark mode, and again in light mode.

**Why this priority**: Ken asked for it, after being able to see the picture at all.

**Independent Test**: with a photo showing, then a drawing with a clear background, switch the Mac between
light and dark.

**Acceptance Scenarios**:

1. **Given** a picture is showing, **When** the Mac switches between light and dark, **Then** the page around
   it follows and the picture's own colors don't change.
2. **Given** dark mode and a picture of dark lines on a clear background, **When** it shows, **Then** it's on a
   pale tinted backing and the lines can be seen.
3. **Given** dark mode and a photo, which has no clear parts, **When** it shows, **Then** there's no backing to
   be seen around it.

---

### User Story 3 - Everything else a page does (Priority: P3)

He follows a link from a note to a photo, goes back, and sees a picture change when it's saved again.

**Why this priority**: a picture is one more thing the window shows, so the window should act the same.

**Independent Test**: link to an image from a note, click it, go back, then replace the image on disk.

**Acceptance Scenarios**:

1. **Given** a note links to an image file, **When** he clicks the link, **Then** the picture shows in
   Viewmaster, and ⌘[ takes him back to his place in the note.
2. **Given** a picture is showing, **When** the file is saved again, **Then** the new picture shows.
3. **Given** File > Open… or `open -a Viewmaster`, **When** he picks or hands over an image, **Then** it opens
   by the same rule as a note.

---

### User Story 4 - Look closer (Priority: P2)

A photo is shrunk to fit and he wants to read the label in it.

**Why this priority**: his photos are far bigger than any window; without zoom he'd need Preview for the detail.

**Independent Test**: open a photo from `~/Notes/homelab/photos`, then use ⌘0, ⌘+, ⌘− and ⌘9.

**Acceptance Scenarios**:

1. **Given** a photo shrunk to fit, **When** he presses ⌘0, **Then** it's at full size and he can scroll to every
   part of it.
2. **Given** a picture at any size, **When** he presses ⌘+ or ⌘−, **Then** it steps larger or smaller from the
   size it is, keeping the middle of what he was looking at in view.
3. **Given** a picture at any size, **When** he presses ⌘9, **Then** the whole picture is as large as fits the
   window, a small one enlarged.
4. **Given** a zoomed picture, **When** he goes to another file, **Then** that one shows at its normal size.

---

### Edge Cases

- A file named as an image whose contents aren't one: the window names it and says it can't be drawn.
- An image cut short, as by a broken download: as much of it as there is shows, or the window says it can't be
  drawn. The Mac doesn't tell a cut-short photo from a whole one (research).
- An empty file: the window says it's empty.
- An image that takes noticeably long to load: the spinner, as for any file, and he can click something else.
- An image iCloud hasn't downloaded yet: it downloads, then shows.
- A moving GIF: it plays.
- An icon file holding many sizes: the largest shows.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Selecting an image file MUST show its picture on the page, with the page's background and
  margins. PNG, JPEG, HEIC, GIF, TIFF, WebP, BMP and ICNS MUST be covered.
- **FR-002**: A picture MUST open at its own size, or shrunk to fit the window with its proportions kept, as an
  SVG does. It MUST NOT be larger than its own size unless he zooms in.
- **FR-003**: A photo MUST show the way up its camera recorded.
- **FR-004**: The page MUST follow light and dark mode. The picture's own colors MUST NOT change.
- **FR-005**: In dark mode, every picture with clear parts, SVGs included, MUST show on a light backing the size
  of the picture. The backing MUST be a pale grey or cream, never white. In light mode there's no backing.
- **FR-006**: For a picture, SVGs included, View MUST offer Actual Size (⌘0) for full size, zooming in (⌘+) and out
  (⌘−), and Zoom to Fit (⌘9), which makes the whole picture as large as fits the window, enlarging a small one.
  Zoom to Fit MUST be dimmed for anything else. The zoom belongs to the picture showing, as text size does to a
  note: another file starts at its normal size, and Back or a relaunch returns a picture at the zoom he left.
- **FR-012**: Full size MUST be one image pixel to one screen pixel, on Retina screens and others alike. For an
  SVG, or any image with no size of its own in pixels, Actual Size MUST do the same as Zoom to Fit.
- **FR-007**: Live update, Back and Forward, links, File > Open…, and files handed in from Finder, the Dock or
  the command line MUST work for an image as they do for a text file.
- **FR-008**: View > Show Source MUST be dimmed for an image; only an SVG has source to show.
- **FR-009**: An image that can't be shown MUST say so in the window, by name and with the reason.
- **FR-010**: A large image MUST NOT freeze the window. He can pick another file while one loads.
- **FR-011**: Nothing MUST be written to the image or its folder (constitution II).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every image in `~/Notes` and in this project shows as a picture: none says "No preview available".
- **SC-002**: A photo straight from Ken's phone shows within a second of the click, on the Mac he's using.
- **SC-003**: No picture is shown sideways, stretched or cut off.
- **SC-004**: Ken reviews it live, in light and dark, and says it's what he wants.

## Assumptions

Claude's choices, for Ken to confirm or change:

- A picture fits the window the way an SVG already does, rather than filling its width and scrolling.
- Camera raw files and Photoshop documents aren't covered; there are none in `~/Notes`, `~/ai` or `~/dev`.
- Finder offers Viewmaster under Open With for images, never as the default, as it does for text files.
- No file details on the page. File size, dimensions and color depth are being considered for the status bar
  (Ken, 2026-12-27, #100), for text files as well as images, so they aren't part of this feature.
