# Survey: HTML files (spec 011, #112)

From two read-only passes over the code, 2026-12-30. Nothing was run. What's said about WebKit is inferred unless a
file is cited, and is listed at the end to be measured.

## In short

- **Every page so far is one Viewmaster wrote itself.** Loading, live update, find, size, links and the place all
  assume it. HTML is the first page it didn't write. What's missing is a name for who made a page, and so what the
  page may do.
- **HTML can't load the way notes do.** That way, a script in it could probably read any file Ken can and send it
  away. It needs a web view set up for it, its own way of being served, and its own rules for where it may go.
- **Since a page may load from the web, sending can't be stopped.** Safety rests entirely on what it can read.

## What exists to build on

- `PageID` already tells a file's page from its source, so Show Source needs little.
- `PaneLoader` works off the main thread, drops stale answers, shows the spinner, and can swap in a new web view.
- `FilePage.bitmap` is the pattern for content loaded by a versioned address instead of being put in the page.
- `SizeCommand` and `PageSizing` name every size command; the menu and toolbar only ask.
- `find.js` needs none of Viewmaster's own markup, only its highlight colors (`viewmaster.css:184-192`).
- A page whose process dies is reported by name, or loaded again (`PageView.swift:248-259`).

## What wants to exist

- **A page's origin:** built by Viewmaster, or a file shown as it is. It replaces the `html` and `fragment` pair in
  `RenderedPage`, and lets Core decide whether to update in place, load again or do nothing.
- **One Core type for what a page may load and where it may go.** Today that's spread over
  `PageBuilder.contentSecurityPolicy`, `PageFile`, `isOwnPage` and `decidePolicyFor`. As a plain value it's tested
  without a window.
- **`viewmaster.js` in two parts:** place, links and selection, which suit any page, and the rest, which is for
  Viewmaster's own pages. HTML gets only the first, out of the page's reach.
- **A landing page that knows its kind.** `FolderLanding.swift:29` looks only for Markdown and
  `SelectionPreview.swift:119` assumes it, so an `index.html` would be read as a note.
- **A whole-page zoom,** kept apart from the text size, or the source would inherit it.
- **The picture tint as a color in `Theme`.** It's only in `viewmaster.css:110`, as a clear color over the dark page.

## Closing a page off

- **What a page is served** has to depend on which page asks, and on the kind of file.
- **HTML can't use the notes' security policy,** because it loads from the web.
- **The app's own scripts and messages** have to be out of an HTML page's reach.
- **Only a real click** may take the window anywhere (FR-006).

**Ways to load it.** Today's scheme and a string with a base address read too much or load too little. A file address
with folder access fails for `../shared.css` and across drives. A sandboxed frame breaks find, zoom and the place.
The best candidate is a new scheme with the page and its files on different hosts, so files load but can't be read,
with a list in Core of the kinds it serves: pictures, styles, scripts, fonts and media, never notes, text or data.

**Ways out to cover:** pictures drawn to a canvas, style rules, captions, SVG references, workers, frames, fonts,
links whose target is a private file, `..` in an address, redirects from the web, and an address changed before a
reload.

## What goes wrong otherwise

- **Slow web content hides the page.** The web view stays hidden until everything has loaded (`PageView.swift:61,
  196-203`), so one slow picture from the web breaks SC-003.
- **A page that hangs after loading** isn't "busy", so the next file would load into the stuck web view.
- **A page that crashes after loading** would be loaded again forever.
- **A first load that fails** isn't handled (`PageView.swift:241` covers only later ones), so the pane may stay blank.
- **Live update puts text into the page,** which doesn't run its scripts. HTML has to load again.
- **Find keeps an index of the text** until the app says it changed (`find.js:87`); these pages change themselves.
- **Message boxes and the camera have no handling.** Without it the Mac asks about the camera, against the spec, and
  a page that keeps opening boxes could lock the window.
- **The tint can change a page.** Set in the wrong place, it stops a page's own background from filling the window.
- **Older text encodings:** files are read as UTF-8 only (`FolderReader.swift:38`), so Show Source would refuse one.
- **A script's own click** probably looks like a real one, so clicks have to be told apart.
- **A saved stylesheet beside the page** isn't noticed (`DiskChanges.swift:49-54`). The spec covers only the file.

## Tests

- Hostile pages have to be loaded for real, each with a control showing the attack works with the protection off.
- Tests can't use the network, so a second scheme has to stand in for the web.
- Coverage reads the page's own scripts where the page can see them (`PageCoverage.swift:59-71`); scripts moved out of
  the page's reach would count as never run.
- `clickLink` makes a script's click, so HTML tests need a real one (`TestWindow.click(at:)`).
- These change: `FileKindSpec`, `FileFactsSpec` and `OpenDialogChoiceSpec`, where HTML isn't shown yet.

## Decisions this touches

- `ARCHITECTURE.md`: one scheme for all files (2026-12-05), the security policy (2026-11-29), and loading idle pages
  again (2026-12-26) are revised.
- #125, pinch to zoom, comes after this milestone for every kind of page (Ken, 2026-12-27), so the spec leaves it
  out. The whole-page zoom has to be one a pinch can join.
- #133: links in an HTML page have to be reachable from the keyboard.

## To measure before the plan is final, on macOS 26 and 27

- Each way out above, under the chosen way of loading, with its control.
- Whether fonts, script modules, what a page saves for itself, and files in `../` work there.
- Whether scripts and messages kept apart from the page are really out of its reach, frames included.
- What a script's click, a redirect, a new window and a form look like to the app.
- Whether find's highlights show when set from outside the page's own scripts.
- Whether an endless script delays the next file or another window.
- The place under whole-page zoom, and the tint on pages that style only their body.
- Whether a location request can be refused on macOS 26.
