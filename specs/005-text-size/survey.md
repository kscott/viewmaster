# Survey: text size (spec 005, #72)

2026-12-25, on `issue-72`. Read from the code, the docs, the theme's CSS and the macOS SDK headers.
Nothing has been built or run, so the list under "Only a trial build can prove" is open.

## The short version

- **WebKit's own zoom doesn't fit.** `pageZoom` scales images along with the text, and there's no
  public text-only zoom for its current web view.
- **The theme makes it easy.** Every on-screen font size in it is relative, so changing the page's
  base font size scales all the text and leaves images' own sizes alone.
- **The size belongs with what the window remembers**, beside the place in the page. That gives
  relaunch and per-window behavior without new storage.
- **The risky parts** are ⌘+ without Shift, holding the reading place while the text rewraps, and
  storing the size so that a bad value can't lose the remembered windows.
- **Recommendation:** a short throwaway trial before the plan, as with Find.

## What exists

- **The page:** `PageView.swift`. `PageCoordinator.show` (82–96) loads a new note afresh, updates the
  same note in place, and does nothing when the text hasn't changed. A change of size alone would
  land in that last case and be ignored.
- **In-place updates** replace only what's inside `#wrapper` (`viewmaster.js` 77–83), so a size set
  on the page's root survives them.
- **What a window remembers:** `WindowState`, stored on every change. `PagePlace` (file and scroll
  offset) already has the lifetime this feature wants: cleared by another note, back at relaunch.
- **"Is a page showing?"** is `PaneContent.showsPage`, made in spec 004 with this feature in mind.
- **Menus:** `FindCommands` is the model for commands on the front window. `MenuShortcuts` already
  refreshes dimmed items before every ⌘ shortcut.

## Ways to size the text

| Way | Images keep their size | Text rewraps | Public |
|---|---|---|---|
| `WKWebView.pageZoom` | No | Yes | Yes |
| `WKWebView.magnification` | No | No (inferred) | Yes |
| WebKit's text-only zoom | Yes (inferred) | Yes (inferred) | No |
| The page's base font size, in CSS | Yes, see below | Yes | Yes |

The CSS way is the one to plan on. Set it on the root, not on `#wrapper`: headings are sized from
the root and would be left behind.

## Where it lands

- **Core, new `TextSize`:** the steps, the limits, and whether it can go bigger, smaller or back to
  normal. `FindPosition` is the nearest model.
- **Core, `WindowState`:** an optional size beside `place`, and one tested rule that clears both when
  another note is picked. Today that rule is an `if` in the app (`FolderWindowModel.apply`,
  156–171), untested. Keeping it in one place also makes "not permanent" cheap to reverse.
- **App:** the size travels to `PageView` as the starting offset does. `show` has to handle a change
  of size alone. On a fresh load the order is size, then scroll, then show.
- **`viewmaster.js`:** one function that sets the size, holds the reading place and returns the new
  offset.
- **New `TextSizeCommands`** in the View menu.

## What goes wrong if the plan misses it

- **One unreadable size loses every remembered window.** `OpenFolders` (18–20) falls back to no
  windows when anything in it can't be read. The size has to be optional, and a value that no
  longer matches a step has to snap to the nearest one, since the live review may change the steps.
- **The size can't live inside `PagePlace` as it is.** `didScroll` (119–123) makes a new one on every
  scroll, which would drop the size.
- **Find's reset isn't the one to copy.** It resets whenever no page shows, which happens briefly at
  every relaunch, so the size would never come back.
- **The stored place goes stale.** After a change of size the same offset is different text. The
  size and the new offset have to be stored together.
- **⌘+ while a note is loading** could act on the old page. The size is applied again when loading
  finishes.

## Limits of the CSS way

- **Images that fill the pane shrink a little as text grows**, because the page's side margins are
  sized from the text (`viewmaster.css` 10). FR-002 says images keep their size, so the plan should
  fix the margins.
- Text that a note sizes itself, in raw HTML with pixels, won't change.
- Long addresses may run past the pane's edge at big sizes: the theme doesn't break them (inferred).
- Deeply nested lists get narrow at big sizes, since their indent grows too.

## Constraints and decisions it touches

- No open `question` issue blocks it.
- **Themes (#35, #61):** every later theme has to size its text relative to the root. That goes in
  the decision log, with a test that reads the bundled CSS.
- **Print (#73):** the theme prints body text at a fixed size but headings from the root, so an
  enlarged note would print with outsized headings unless the size is for the screen only.
- **PDFs (#58):** they'll likely want the same menu items, so the commands ask the window, not the
  web view.
- **A deleted note (#81):** it will go to nothing selected, another way of leaving a note. The
  clearing rule in Core covers it.

## Tests

- New `TextSizeSpec`; more in `WindowStateSpec` (the clearing rule) and `OpenFoldersSpec` (windows
  stored before sizes existed, and a size that can't be read).
- The menus, `PageView` and `viewmaster.js` have no tests, so the live review covers them.

## Only a trial build can prove

- ⌘+ with and without Shift, with the focus in the sidebar, the page and the find bar.
- The reading place holds while the text rewraps.
- Find's highlights stay on the right words after a change of size.
- How the biggest size looks in a narrow pane.
- The wait per press in a very long note.
