# Survey: links between notes (spec 006, #40)

Two agents read the codebase on 2026-12-25; nothing was built or run. "To test" marks what nobody has
seen happen yet.

## Settled with Ken

Answered the same day: a status bar; only notes he paused at; yes. The answers are in spec.md.

- **How the window says a file couldn't be found.** Today every problem replaces the page, and this one
  mustn't. Nothing in the app shows a message over a page. Whatever this uses is the natural answer to
  #81 (telling him the note he was viewing was deleted), where he suggested "some kind of flash message,
  or something in a status bar at the bottom of the window".
- **Arrowing through the sidebar.** Each press of the down arrow shows another note, so Back would step
  through every note he passed.
- **Jumps inside one note.** Whether a click on a heading or footnote link is somewhere Back returns from.

## What the narrowest window becomes

The page column's minimum (510 points) fits the title and the find bar, nothing more. With the
narrowest sidebar (180) that's 690 of the window's 700-point minimum. The arrows need more, so the
narrowest window gets wider. How much is to be measured.

## Already there

- Every click on a link reaches `PageCoordinator`, which asks Core's `LinkPolicy` and does what it says.
  Links to files get `.ignore`.
- Selecting a note deep in closed folders works: the sidebar opens down to it as the folders are read,
  and scrolls to it.
- `AppDelegate.show(folder:state:)` can open a window on a folder with a note selected. It's private, and
  a window has no way to ask for it.
- Changing the selection already closes Find and puts the text back to normal size.
- `TextSizeItems`, `FrontFolderWindow` and `MenuShortcuts` are the pattern for the menu items;
  `FindBarController`'s toolbar item is the pattern for the arrows.

## New pieces the design needs

- **What a link leads to.** `LinkPolicy` grows from the address alone to the address plus facts from disk:
  show it here, open a window, open its app, show it in Finder, or nothing there. The facts come from
  `FolderReader`, whose private single-item lookup is nearly right.
- **A trail**, in Core: a plain value per window, holding what was shown and the place in each. Not in
  `WindowState`, which is stored on every change.
- **The page's own file.** A page knows its folder but not which file it is, so a link to the note already
  showing can't be recognized.
- **Where a page starts:** the top, a place, or a heading. Today only a place.
- **A message over the page**, with its words from Core.

`FolderWindowModel` is near the lint limit for its size, so navigation gets a type of its own, as Find
did.

## What goes wrong if it's missed

- **The place gets lost.** Scrolling is reported 250 ms after it stops, and a report that arrives after
  the note changed is dropped. Scroll, click a link at once, and Back lands in the wrong spot. The page
  has to be asked for its place before leaving.
- **A place only fits the size it was recorded at.** Back shows a note at normal size, so a place recorded
  at 150% is wrong. The page has to work out the same spot at the new size.
- **A blank flash.** A note whose folder hasn't been read yet draws an empty pane until every pending read
  is done. A linked note should show straight from disk while the sidebar catches up.
- **Hidden notes say "was removed".** The sidebar's list leaves out names that start with `.`, and the pane
  takes anything not listed as deleted.
- **Links inside the note that's showing do nothing,** because a page only moves on load when the document
  changes.
- **Apps look like folders.** `.app` is a folder on disk, so it has to be caught before the folder case.
- **Spelling.** The disk ignores capitals and the sidebar doesn't: a link to `Plan.md` for `plan.md` must
  select the name as listed. A folder reached through a symlink has two spellings of its path.
- **A link to the opened folder itself** means nothing selected; selecting its address leaves the pane blank.
- **A folder's second click closes it** in the sidebar, so a link can't reuse the sidebar's click.
- **Empty links** (`[x](#)`) arrive looking like a link to the folder.
- **Right-click > Open Link and literal `file:///` links** may get past the app's handling. To test.
- **Two windows on one folder come back alike.** After a relaunch both get the first window's note. That's
  true today, and links that open new windows would make it common. Worth fixing here.

## Also touches

- #80 (a symlink's kind comes from its target): use the one existing check, so fixing it fixes links too.
- #66 (double-click a folder for its own window) can use the same way to open a window; not settled here.
- The find bar already has left and right arrows, so while finding there are two pairs in one bar. For the
  live review.
- Links that belong to other apps, such as `tel:`, do nothing today. His Notes have none. The spec says no
  link does nothing, so they go to the Mac to open, as mail links do.
- `ARCHITECTURE.md`'s backlog asks for one way of calling the page's script; new calls use it.

## Tests

`LinkPolicySpec`'s "nothing happens yet" tests are replaced. `SelectionPreviewSpec`, `FolderReaderSpec`,
`PageAddressSpec`, `PaneContentSpec` and `OpenFoldersSpec` grow, and the trail gets its own file.
