# Survey: PDF files

**Date**: 2027-01-01 · **Spec**: [spec.md](spec.md) · **Issue**: #58

Two agents read the whole codebase and the PDF viewer's headers, and tried the viewer in small throwaway programs
outside the repo. "Measured" means seen in those programs, on small made-up PDFs. "To try" means nobody has checked.

## In short

- Most of the window already works for any kind of file: picking, links, File > Open…, the menus, the toolbar.
- The layer that finds, scrolls and restores a page assumes a web page. That's the main piece of work, and it
  leaves the code better for everything else.
- The Mac's PDF viewer does most of what the spec asks. Its search doesn't: Viewmaster has to do its own matching.
- The riskiest parts should be tried in a prototype before the plan depends on them.

## What's there to build on

- `FileKind.pdf` exists. `FileKind.isShown` is the one switch that lets links, the Open dialog and files handed in
  from Finder accept it.
- `PaneLoader` makes a page off the main thread, drops late answers and shows the spinner. A PDF has to report
  `didLoadPage` as a web page does, or the spinner never stops.
- `FindOptions`, `FindPosition`, `RecentSearches`, `FindPasteboard`, and most of `PageFinder`.
- `SizeCommand` decides for the menu and the toolbar together. `PictureZoom` already steps from the size actually
  drawn, which is what ⌘− after a pinch needs.
- `showsHiddenItems` is the pattern for remembering the thumbnails per window: an optional stored value, so windows
  saved by an older version still open.

## What the design should add

In order of value. Names are suggestions.

- **A protocol for the page on screen**, which the web view and the PDF viewer both meet: give the place, go to a
  place, search, show a match, give the selected text, take the keyboard. `FindScript`, `PageScript`,
  `PageNavigator`, `PageFinder` and `FindBarController` stop knowing about the web view.
- **A name for what draws a page**, replacing `RenderedPage.isFile`. A yes or no can't hold a third kind.
- **A place that fits a PDF**: a page and a point on it. Scroll distance means somewhere else once the width changes.
  It also covers a PDF replaced by a shorter one. Saved windows must still open.
- **One value for how he left a page**, its place and size together. They travel separately today, in many places.
- **A zoom that knows what "fit" means**: filling the width for a PDF, the whole picture for an image.
- **Find's matching rules apart from JavaScript**, in Core, run over plain text.
- **The pale tint as a theme color.** It's only in the stylesheets today; a test should hold the copies together.
- **A pane that asks for something**, for the password. The pane can only show a message now.

Core can't import PDFKit, which brings AppKit with it. Core can tell damaged from locked with CoreGraphics, as
`Bitmap` uses ImageIO.

## The PDF viewer against the spec

| Spec | Finding |
|---|---|
| Fill the width (FR-002) | Built in. Measured: it follows resizing and goes by the widest page. Setting any zoom turns it off, which is what's wanted |
| Find (FR-005) | Its own search won't do. Measured: `Ken's` misses `Ken’s`, and words split by a line break don't match. Matching the page's text ourselves worked on simple PDFs |
| Never freeze (FR-016) | Measured: opening 1,500 pages took 1 ms; searching them took 1.6 s, so searching can't be on the main thread |
| Bars over the page | No setting for it. Insetting the viewer's inner scroll view worked, but that view isn't part of its public interface |
| Dark tint (FR-004) | Drawing over each page is supported. To try: with highlights, and when light changes to dark |
| Forms | Fields can be typed in unless each is made read-only, in memory |
| Scripts and programs (FR-013) | A PDF can carry both as actions. Each has to be stopped at one gate; to try: that every click goes through it |
| Links (FR-010) | Left alone, web links skip Viewmaster's rules. Nothing reports what he's pointing at, so that's ours to add |
| Password (FR-012) | Built in. A wrong password is reported |
| Damaged or cut short (FR-015) | Measured: refused cleanly |
| Thumbnails (FR-009) | Built in, and they mark the page he's on |

One crash to design around: asking for the address of a link to another PDF can stop the app when there isn't one.

## Where it touches what's settled

- The strip sits inside the page's pane, not as a third panel, so #39 (fixed panels) stays open. It shares the
  pane's 560-point minimum.
- Pinching a PDF is smooth, because the viewer's own pinch is. Whether text moves in steps is still #125's to settle.
- #42 (outline) stays open.
- Tests that use a PDF as the example of a file Viewmaster can't show need another example.
- The window tests wait for a web page, so they need a way to wait for a PDF, and a PDF made in code to show.

## Gaps in the spec, with a proposed answer

- **A link to `report.pdf#page=3`** goes to that page, as in a browser.
- **Pointing at a link to a page in the same PDF** shows "Page 12" in the status bar.
- **Thumbnails in dark mode** are tinted like the pages.
- **Find** matches words split across two lines, as in a note, which Preview may not. SC-003 changes to allow it.
  A match doesn't cross from one page to the next.
- **The password** is kept in memory until he quits, so saving the file again or going Back doesn't ask twice.
- **A PDF that forbids copying** stays that way, as in Preview.
- **A PDF's own Print button** does nothing; there's no printing yet (#73).
- **The strip's width** is fixed.
- **A PDF caught half-written** keeps the last good version for a few seconds, then says it can't be shown.
- **Over 100 MB**, it says it's too big, as any other file does now.

## Try first

Before the plan, in throwaway programs:

- Find by matching the page's text, off the main thread, on real PDFs.
- The bars over the page, and where the first page starts.
- The tint with highlights and thumbnails.
- The gate for links, scripts and programs, and read-only forms.
- A pinch, then resizing the window.
