# Research: PDF files

Tried on 2027-01-01, macOS 27.3, in throwaway programs outside the repo: find on the PDFs in `~/Notes`, the rest on
PDFs made in code. "To check" means it waits for the implementation.

## R1: Find matches the page's text itself

- **Decision**: Core runs `FindPattern` over each page's text and gives back a page and a range; PDFKit turns each
  into a selection to highlight.
- **Why**: on every PDF in `~/Notes` it found all that PDFKit's own search did, and more where a phrase runs onto the
  next line. Every match selected exactly its own text. PDFKit's search misses `Ken’s` when asked for `Ken's`.
- **Speed**: reading the text of 108 pages took 0.15 s, once; each search after that about a millisecond.
  Highlighting 800 matches took 0.02 s.
- **Threads**: reading worked off the main thread, in a second copy of the document that nothing else touches.
- **Known limit**: a word hyphenated across two lines isn't found whole. PDFKit's search doesn't find it either.

## R2: The bars over the page

- **Decision**: the view's public safe area. The title bar's part is taken up by itself; the bottom bars' part is
  added with `additionalSafeAreaInsets`.
- **Why**: measured, both reach the viewer's inner scroll view, so there's no need to go looking for it. The first
  page starts below the title bar and shows through it.
- **To check**: the same inside the app's SwiftUI pane, and the bottom bars' color over a PDF.

## R3: The dark tint

- **Decision**: fill the page with the tint, then draw the page on it, in dark mode only. Multiplying the tint over
  the page, the first choice, dimmed its pictures too. For the thumbnails, a layer over
  the strip that multiplies, and lets clicks through.
- **Why**: both came out the right color. Switching light and dark redraws by itself. Highlights stay clear, and the
  current match can have its own color.

## R4: Fill the width, zoom and pinch

- **Decision**: `autoScales` while he hasn't zoomed. Any zoom turns it off; ⌘9 turns it on again.
- **Why**: measured, it follows the window, and a pinch turns it off and says so. After a pinch the size stays when
  the window is resized.
- One zoom for pictures and PDFs: `PictureZoom` is renamed `Zoom`. Its `automatic` is "as it opens", which for a PDF
  is the width. So there's nothing new to store.
- **Rejected**: a zoom of its own for PDFs, a fourth size carried through the window state, the trail and every view.

## R5: The size it would print

- **Decision**: 100% is printed size on the screen the window is on, from the screen's own width in points and in
  millimeters. A screen that doesn't know its width uses one point for one point.
- **Why**: a point is a different size on each screen, and smaller than a printed point on most, so PDFKit's own 100%
  isn't what the spec says.

## R6: Every click goes through one gate

- **Decision**: override `perform(_:)`, and never call PDFKit's own.
- **Why**: measured, a web link, a link to a page (stored either way) and a Print button all arrive there, and
  nothing happens unless we do it. A script or a program arrives as an action too, so it's refused in the same place.
- A link becomes an address, as a note's does, and goes by `LinkTarget`. A link to one of its own pages becomes
  `#page=12`, the form browsers use, so the trail, the status bar and links from notes all share one path.
- **Trap**: asking PDFKit for the address of a link to another PDF stops the app when there isn't one. Read it
  through key-value coding, which can answer nil.
- **To check**: a script set to run on opening. PDFKit isn't known to run them; a hostile PDF in the tests proves it.

## R7: Forms

- **Decision**: make each form field read-only in the copy in memory, a page at a time as pages appear.
- **Why**: measured, a read-only field takes no typing or clicks; a normal one opens an editor. Nothing is written,
  because nothing calls PDFKit's save.

## R8: The file is read once, whole

- **Decision**: Core reads the bytes off the main thread, checks them with CoreGraphics, and passes them on. The view
  and the search each open their own document from those bytes.
- **Why**: a file being rewritten can't change under the viewer, iCloud's wait is off the main thread, and the last
  good version is still there when the next can't be read. 1,500 pages opened in 1 ms.
- **Rejected**: opening by address, which reads from the file as he scrolls.

## R9: Passwords

- **Decision**: Core checks the password with CoreGraphics. The app keeps those that worked in memory, by file, for
  every window, until he quits.

## R10: Half-written files

- **Decision**: when a PDF that's showing can't be read any more, it stays for 3 seconds, tried again each half
  second. Then the window says what's wrong. A PDF deleted or moved away goes by the rule there is now, at once.

## R11: The place

- **Decision**: a page, and a point on it. Never a scroll distance, which means somewhere else once the width changes.

## Also found

- A PDF view can't be its own delegate: it calls itself until it crashes.
- PDFKit keeps its own Back and Forward, which stays unused. The trail is the window's.
- PDFKit's right-click menu offers page layouts and sizes of its own. Only what acts on the selected text stays.
