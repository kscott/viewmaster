# Survey: Text files

**Feature**: [spec.md](spec.md)

**Surveyed**: 2026-12-26, by reading the code. Nothing was built or measured. "Inferred" marks what still has to
be proven.

## In short

- **Most of it fits.** Code, plain text, tables and SVG are fragments in the page Viewmaster already builds, and
  the bundled highlighter knows every language the spec needs.
- **HTML doesn't fit.** Loaded the way pages are now, a script in it could probably read any file Ken can and
  send it to the web (inferred). It needs a web view of its own, closed off from the app and from other files.
- **The spinner is a real change.** The app assumes that selecting a file and showing it are one step.
- **Sideways scrolling** needs work in Find, text size and the remembered place, which only know up and down.

## What exists to build on

- `PageBuilder.page` wraps any fragment in the themed page. `viewmaster.js` highlights any `pre[lang] > code`.
- Highlight.js 11.10.0 as bundled has Swift, bash, Python, Ruby, Makefile, JSON, YAML, INI and TOML, XML (HTML,
  plist and SVG with it) and plain text.
- `FolderReader.text` reads UTF-8 and names the file when it can't.
- Find, text size, the bars and the trail ask whether there's a page, not whether it's Markdown.
- `FolderWindowModel.reading` is the pattern for work off the main thread; `PageFinder.searchID` is the pattern for
  dropping a stale answer.
- `TextSizeItems` is the pattern for a View menu item that acts on the front window.

## What wants to exist

- **"Viewmaster shows this", apart from "opening it would run it".** `FileFacts.Kind` answers both today. The Open
  dialog needs a script to be choosable while a link to it still goes to Finder. `Kind` stays the rule for links.
- **A language, chosen in Core** from the extension, then the known name, then the `#!` line. The sidebar lists by
  name alone and mustn't open files to do it, so the last step happens when the file is read.
- **One maker per kind of fragment** (source, table, picture), as `MarkdownRenderer` is for notes, with
  `SelectionPreview` only choosing. They share one HTML escape, now private to `PageBuilder`.
- **An identity for what's showing:** the file and whether it's the page or its source. A path stands for it now.
- **A request for the pane**, numbered, run off the main thread, its answer dropped if he's moved on. This clears
  the backlog item about the main thread, for notes too.

## Seams and what goes wrong

**Loading in the background**
- The page's identity comes from the selection, not from the page (`FolderWindowModel.documentID`). Once the page
  arrives later, the old page would load under the new file's name, and its place would be kept for the wrong file.
  The identity has to travel with the page.
- The spinner goes over the page. Replacing the page with it destroys the web view, loses the place he left, and
  closes the find bar on every live update.
- `notReadYet` is retried only when a folder is read, so one that arrives late would stay blank.

**Giving up colors**
- Highlighting runs in one go as the page loads, and no timer can stop it. While it runs, Find and the next file
  wait. The way out is to show the text first, color it in a worker, and stop the worker when it's too slow.
- Swapping colors in must tell Find and the held place, which point into the text. A live update must not flash the
  colors off.
- If WebKit's page process dies, nothing says so: a blank page. A huge file makes that likelier.

**Sideways**
- The page itself scrolls, as in the trial. A block that scrolls inside the page puts its scroll bar at the end of
  the file, which is what tables do now.
- Find scrolls only up and down, so a match off to the right would never come into view (`find.js`, `reveal`).
- The place and the text size keep only how far down he is.

**HTML**
- Anything but the app's own page is treated as a clicked link, frames and redirects included.
- The page script needs Viewmaster's own markup, and the app listens to messages from any page it shows.
- ⌘+ does nothing on a page that doesn't use the theme.

**SVG**
- As an image its scripts don't run (inferred). The same address after an edit looks unchanged, so live update has
  to be made to notice.
- Fitted to the window needs a rule for height; today images fit only the width. A broken SVG must be named.

**Smaller traps**
- `SidebarSymbol` looks at the code languages first: adding SVG or plain text there changes their icons.
- Reading JSON and writing it back can reorder it and change its numbers. Indent the text itself.
- 14 points is `0.875rem`: a test holds the stylesheets to relative sizes.

## Tests

- Change: `OpenDialogChoiceSpec` (CSV and scripts become choosable), `FileKindSpec` (`Makefile` and `.gitignore`).
- Must not change: `FileFactsSpec` and `LinkTargetSpec`, which guard what links do.
- The page scripts have no automated tests, so Find sideways, coloring and HTML rest on the live review.

## Decisions this touches

- `ARCHITECTURE.md`, 2026-11-29: kinds go by extension only, with `.txt` and `.html` to Quick Look. Replaced.
- `ARCHITECTURE.md`, 2026-11-29: only the theme's scripts run. HTML files become the exception.
- `ARCHITECTURE.md`, 2026-12-26: one rule for the dialog, the sidebar and links. It becomes two.
- Open questions it brushes against and doesn't settle: #97 (image sizing), #52 (front matter, which Show Source
  reveals), #35 (Viewmaster's own look).

## To measure before the plan is final

- Coloring, drawing and table time inside the app, by size.
- Whether a worker loads under the page's security policy.
- Whether a file shows right away while another is still being colored.
- That a script in an HTML file can't read other files or reach the app.

## Suggestions for Ken

Answered the same day. HTML is its own feature (#112), and what it may do is settled there. Show Source was left
to Claude ("do what makes sense"). Links changed too: one to any file Viewmaster can show opens in Viewmaster
("bias to viewmaster capabilities"), so links, the sidebar and the Open dialog keep one rule after all, and
`FileFactsSpec` and `LinkTargetSpec` do change. The suggestions as made:

- **HTML is a step of its own, right after this one.** It shares almost nothing with the rest, and it's where the
  risk is.
- **An HTML page can show pictures and styles from disk but can't read other files,** as in Safari.
- **⌘+ on an HTML page zooms all of it,** pictures included, as in a browser.
- **Show Source lasts until he goes to another file.** It isn't a stop for Back, and a relaunch shows the page. It
  works on a folder's README too.
