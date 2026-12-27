# Research: Text files

Measured on 2026-12-26 on Undici, in a windowless WebKit view with the app's own theme files, on made-up files.
Real notes were timed by size only. A web view in a window also has to paint, so the live app may be a little slower.

## Coloring runs in the page for short files, and in a worker for long ones

| File | Plain page shows | Coloring | Putting colors in |
|---|---|---|---|
| Swift, 100 KB | 52 ms | 18 ms | 12 ms |
| Swift, 1 MB | 74 ms | 103 ms | 120 ms |
| Swift, 10 MB | 286 ms | 995 ms | 1,556 ms |
| JSON, 100 KB | 83 ms | 35 ms | 64 ms |
| JSON, 1 MB | 83 ms | 247 ms | 632 ms |
| JSON, 10 MB | 195 ms | 2,629 ms | 10,309 ms |
| JSON, 30 MB | 666 ms | the page's process died | |

- **Decision**: up to 100 KB, the page colors the text as it loads, so it's never seen uncolored. Past that, the plain
  text shows first and a worker colors it.
- **Why**: a worker can be stopped and doesn't hold anything up. It loads from the app's own address under the page's
  current security policy, so nothing in that policy changes.
- **Not chosen**: always the worker, which would flash plain text on every file; highlighting in Core, which would
  need a second highlighter with colors that differ from the ones in notes.

## Colors are given up by what they'd cost

- **Decision**: the worker gets 5 seconds. When it answers, the page counts the colored pieces and allows 3 µs for
  each. If the time spent and the time still to come pass 5 seconds, the text stays plain and a line above it says so.
- **Why**: putting the colors in is the slower half, can't be interrupted, and follows the number of pieces: 2.8 µs
  each in 10 MB of JSON, 3.3 in 10 MB of Swift.
- **Not chosen**: a size limit. The same size costs several times more as JSON than as Swift.

## Tables stop at 500,000 cells

- **Measured**: 100,000 cells in 0.4 s, 500,000 in 2 s, 1,000,000 in 9 s, 2,000,000 in 16 s.
- **Decision**: past 500,000 cells, the file shows as plain text with a line saying why.
- **Why**: the time climbs steeply after that, and it can't be interrupted.

## Text stops at 100 MB

- **Measured**: 50 MB shows in 2 s and 100 MB in about 4 s, wrapped or not.
- **Decision**: past 100 MB, the window says the file is too big to show. The size is checked before reading.

## A busy page is left behind, not waited for

- **Measured**: with a page busy for 4 s, the next file in the same web view waited 4 s. Leaving a half-drawn table
  took 6 to 8 s. In a new web view, the next file showed in under 50 ms both times.
- **Decision**: leaving a page that hasn't finished gets a new web view. A finished page keeps its web view, as now.

## Apex renders one note at a time, off the main thread

- **Found**: Apex keeps shared state (its table of contents, and `strtok` in callouts and metadata), so two renders
  at once aren't safe. It can't be interrupted.
- **Measured**: Ken's biggest note, 608 KB, takes 310 ms; the rest take under 60 ms. A made-up 600 KB note full of
  headings and small tables took 12 s, and 1.2 MB took 18 s.
- **Decision**: a lock around Apex. A request that's stale by the time it gets the lock is dropped before it renders.
  A note past 2 MB shows as its source, with a line saying why.
- **Accepted**: another note picked during a slow one waits for it, under the spinner. Files that aren't notes don't
  wait. A separate process for Apex would fix that and isn't worth it at 310 ms.

## The spinner

- **Decision**: it appears after half a second, over the pane's own background, until the page has loaded. While a
  worker colors, the text can be read and a small spinner sits in the corner. A live update shows none.

## What's text, and what language

- **Decision**: a list of extensions, then known names, both by name alone. Only a file with no extension and no
  known name is opened, and only when it's chosen, linked to or offered in the Open dialog: its first 8 KB say whether
  it's text, and its first line which script it is. The rest are shell, as Ken settled.
- **A program with no extension** isn't text, so a link to it still goes to Finder.
- **A file that's only in iCloud** isn't downloaded to answer that; it's taken for text until it's opened.
- **An extension that isn't on the list** keeps saying "No preview available". Adding one is one line.
- **Not chosen**: the Mac's own file types. They count RTF and HTML as text, and don't know `.resolved` or `.toml`.

## Show Source

- **Decision**: a page is known by its file and its form, page or source. The place he's at in the source isn't kept.
  The note's own place is, so switching back returns to it.
- **A note's source wraps.** Its paragraphs are single long lines, and scrolling sideways to read one would defeat the
  point. SVG source scrolls sideways, as code does.

## SVG

- **Decision**: an image whose data is in the page, so an edit changes the page and live update sees it. As an image,
  its scripts don't run. It shows at its own size, smaller if the window is. Core checks that it's well formed, and
  the window names the line where it isn't.
- **Text size** is dimmed on a picture: there's no text to change.

## JSON

- **Decision**: Core spreads it out by moving through the characters, never by reading it into values and writing it
  back, which can reorder it and change its numbers. It's checked for being valid first; if it isn't, it shows as is.
