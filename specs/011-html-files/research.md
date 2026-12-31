# Research: HTML files (spec 011, #112)

Trials on 2026-12-30, macOS 27.3, in small programs whose web views were never in a window. Not yet run on macOS 26.

## Loading the page

**Decision**: open the file at its own `file:` address, as Safari does, with WebKit's own rules for local files left
on. Nothing of Viewmaster's file scheme is available to it.

**Why**: WebKit gives every local file an origin of its own, so files load but can't be read. It's the native way, it
keeps the file's own text encoding, and it needs no file server of ours to get right.

What a page tried, and what it got. The control is the same page with WebKit's protection turned off.

| Tried | Result | Control |
|---|---|---|
| Fetch a note beside it | Blocked | Read it |
| Fetch from a worker | Blocked | Read it |
| `XMLHttpRequest` for a JSON file | Blocked | Read it |
| Import a JSON file as a module | Blocked | Read it |
| Frame another page and read its text | Blocked | Read it |
| Draw a picture and read its pixels | Blocked | Read them |
| Read another file's style rules | Blocked | Read them |
| Load a note as a script and read the error | "Script error.", nothing more | Named a word from the note |
| Load a note as captions | Blocked | Blocked too, so this one proves nothing yet |
| Change its address, then load again | Refused | Not run |

What loaded: a picture, a stylesheet, a font and a script from `../`; a picture, a stylesheet and a script over plain
`http:`. What a page saves for itself worked.

**Later, on macOS 27.0.1** (GitHub's machine, 2026-12-31): the JSON file imported as a module was read, so WebKit's own
rules aren't enough on every version. A content rule that loads only `.js` and `.mjs` from disk as scripts stopped it
with WebKit's protection off, and the page's ordinary scripts still ran. The app loads every HTML file behind it. A
script with another extension doesn't run.

**Known limits, as in Safari**: a script module stored in its own file doesn't load from disk. A page can tell that a
picture is there and its dimensions.

**Not chosen**: Viewmaster's own scheme, which is made for the pages it writes; a new scheme with files on another host,
which rebuilds what WebKit already does; a sandboxed frame, which breaks find, zoom, the place and saved data.

**Other drives**: a page and its files on a mounted disk image loaded, with access given to `/`. #27 found WebKit's
file access stopping at mount points, so it's checked again in the built app; giving access to the drive's own top
folder worked as well.

## Viewmaster's scripts in the page

**Decision**: a script world of our own (`WKContentWorld`), for the scripts and the messages both.

**Why**: the page's script couldn't see our message handler or anything our script defined, while ours worked.
Highlights set from there were drawn, on a page whose own policy forbids all styles too. Styles go in with
`adoptedStyleSheets`, which such a policy doesn't stop.

## Moving to another address

What each looked like to the app:

| The page's script did | The app saw |
|---|---|
| `a.click()` | A link clicked, the same as Ken's own click |
| `location = …`, a refresh | Other |
| A form sent | A form |
| `window.open` | Nothing: refused without a click |
| A jump to `#heading` | Other, to the page's own address |

**Decision**: a move counts as his only just after a real click or key press, which the browser marks as trusted and
our script reports. Everything else that would leave the page is refused quietly. Moves within the page go ahead.

WebKit never asks about a link to a file that isn't there, so our script passes that click on itself.

## A stuck page

A page with an endless script had its own process: the next page loaded in 58 ms meanwhile, and the stuck process was
gone 2 seconds after its web view was let go.

**Decision**: going to or from an HTML page always takes a new web view.

## Zoom

**Decision**: the web view's own `pageZoom`, in the steps text size has. At 150% the top of the screen stayed at the
same place on the page.

## Dark mode

A page with no background showed white, one that styles only its body filled the window with its own color, and one
that names a dark color scheme showed WebKit's own dark. The tint, set as the page's background from our world, filled
the window.

**Decision**: the tint goes in only in dark mode, when neither the page nor its body has a background and the page
isn't already dark. A page's computed `color-scheme` said "normal" even when it had a dark one, so that can't be the
test; the color of an empty page can. In dark mode the CSS color `Canvas` came out white for a page with no dark look,
and rgb(30, 30, 30) for one with, however it said so.

## Plain `http:`

The trial loaded it, but a bundled app needs `NSAllowsArbitraryLoadsInWebContent` in `Info.plist`. Checked in the
built app.
