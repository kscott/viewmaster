# Data model: text size

## TextSize (Core, new)

How big the page's text is, as a percentage of the theme's own size.

- **Steps:** 50, 75, 85, 100, 115, 125, 150, 175, 200. Judged in the live review.
- **Normal** is 100: the size the theme sets (FR-006).
- **Made from any number,** it takes the nearest step, so a size stored before the steps changed
  still means something.
- **Moving** bigger or smaller goes one step, and stays put at an end.
- **It says** whether it can go bigger, can go smaller, and is normal. The menu dims by these
  (FR-007).
- **Stored** as one number. Anything unreadable there reads as normal: it must never fail, because
  one failure loses every remembered window (`OpenFolders`).

## WindowState (Core, changed)

- **New: the text size,** beside the place. Optional, so state stored by earlier versions still
  reads; none means normal.
- **New rule: changing the selection clears the place and the text size** (FR-005). The state does it
  itself, so it holds for every way of leaving a note: a click, the arrow keys, ⌘-click, and a
  deleted note once #81 is built. It replaces the `if` in `FolderWindowModel.apply`. Setting the
  same selection again clears nothing.
- Opening another folder in the window already starts a fresh state.

## What happens when

| Event | Text size |
|---|---|
| ⌘+, ⌘−, ⌘0 | Moves; the new place is stored with it |
| Another file or folder shows | Normal |
| A folder in the sidebar opens or closes, the page unchanged | Kept |
| The note changes on disk | Kept |
| A failed update loads the page again | Kept |
| Quit and reopen | Kept, with the place (FR-008) |
