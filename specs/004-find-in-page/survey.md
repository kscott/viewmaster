# Survey: find in the page (spec 004, #71)

**After the trial build (2026-12-23):** Apple's find bar counted matches in the page but never
highlighted or stepped through them, so Viewmaster draws its own bar and the page does the
highlighting. `research.md` has what the trial showed; where this survey recommends `NSTextFinder`,
research wins.

2026-12-23, against `main` at `af7ba11`. Read from the code, the docs and the macOS 27.3 SDK
headers, plus one check of what WebKit's web view responds to at runtime. No find bar has been
built or run yet, so the list under "Only a trial build can prove" is open.

## The short version

- macOS has a standard find bar, `NSTextFinder`, and the web view can be searched by it. WebKit on
  the Mac doesn't supply the bar's place in the window or answer the Find menu commands;
  Viewmaster has to do both.
- The code already tells "another note" from "the same note changed on disk", which is the line
  FR-010 needs.
- The risky part is where the bar sits: the page runs under the title bar, which takes the page's
  color, and that look is settled.
- **Recommendation:** a throwaway trial of the bar in the real window before the plan is written.

## What exists

- **The page:** `PageView.swift` wraps one web view. `PageCoordinator.show` (68–82) loads a fresh
  page for a new `documentID` and updates in place for the same one. The web view is reused from
  note to note, so a find bar wouldn't close by itself.
- **The pane:** `PaneView.swift` (11–33) shows a page or a message. Only that switch knows whether
  a page is showing.
- **Menus:** all in `ViewmasterApp.swift` (13–57). Hide Sidebar is the model for a command that
  acts on the front window, through `FrontFolderWindow`.
- **Focus** starts in the sidebar (`SidebarOutlineController.swift` 70–80), so ⌘F has to work from
  there, not only from the page.
- **Nothing for find** is in the sources today.

## What macOS offers

- `WKWebView` is declared a client of `NSTextFinder` (`WKWebView.h` 804–806). It answers through
  methods the headers don't list, so whether Find Next and Use Selection for Find work fully is
  for the trial.
- `NSTextFinder` needs a container for its bar and must be told before the page's text changes
  (`noteClientStringWillChange`).
- WebKit's ready-made find interaction is for iOS only. `WKWebView.find` finds one match at a time
  and has no bar; using it would mean drawing our own, which FR-001 rules out.
- SwiftUI has a built-in group of text-editing menus that includes Find. Whether it shows already,
  or brings Replace with it (FR-006 leaves Replace out), has to be seen in the running menu.

## Where it lands

- **A new type in the app** owns the find bar and the finder. `PageCoordinator` has enough jobs.
- **The bar's place:** either a container around the web view, or AppKit's accessory at the top of
  the split view's pane.
- **The commands** are answered by the window or its split view, which both the sidebar and the
  page reach. AppKit reads the find action from the menu item's tag, and a SwiftUI button sends
  none.
- **Reset** (FR-010): in `PageCoordinator.show`'s new-document branch, and when the pane stops
  showing a page.
- **Live update:** the finder is told before `viewmaster.update` replaces the page's text. When
  that update fails, the same note is loaded afresh, which must not count as a reset.

## What belongs in Core

- **Whether what's showing can be searched**, as a property on `PaneContent`. Text size (#72) and
  Print (#73) need the same answer.
- **Fresh page, update in place, or no change**, as a small tested type. The view decides it now,
  and find would be its second use.
- Find's state stays out of `WindowState`, which is stored for the next launch.

## Constraints

- AppKit's own component, and no digging out private views (`ARCHITECTURE.md`, 2026-12-05 and
  2026-12-21).
- The title bar keeps taking the page's color, and the page doesn't move when the bar opens or
  closes.
- SwiftUI's `@State` can't be used with the Command Line Tools.
- Nothing is written to the viewed folder, and no rules loosen for what a page may load.
- PDFs (#58) will want the same menu commands, so the commands shouldn't assume a web view.

## Questions and decisions it touches

- No open `question` issue blocks it. Searching the folder (#41) stays separate.
- **⌘E:** `docs/spec.md` and #55 propose it for opening the default app; FR-006 gives it to Use
  Selection for Find, the Mac's standard. Both need updating when this is built.
- **The remembered place:** stepping to a match scrolls the page, so that's where the note reopens
  after a relaunch. It follows from how the place is stored now.

## Tests

- `PaneContentSpec` grows for the new property, and the load-or-update type gets its own spec file.
- The bar, menus and focus are checked by live review; the app target has no tests.

## Only a trial build can prove

- The bar appears, takes typing and closes with Esc inside the real window.
- Its place under the title bar: color kept, page still, no match hidden behind it.
- ⌘F, ⌘G, ⌘E and ⌘J with the focus in the sidebar, the page and the bar.
- Find goes on after the note changes on disk, with no stale highlight.
- ⌘G with the bar closed, using text from another app.
- Matches across formatting and in highlighted code; wrapping; the no-match message; Dark Mode;
  typing speed in a very long note.
