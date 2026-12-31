# Research: hidden files on demand (spec 010, #54)

## Measured, 2026-12-30

A throwaway program did the same work `FolderReader.entries` does for each folder, on Ken's Mac. The first figure is
the first run, the second a run right after.

| What's read | Time |
|---|---|
| Viewmaster's hidden folders, all of them, when hidden items are first shown | about 5 ms, then 1 ms |
| `.build` alone | 4 ms, then 0.4 ms |
| `.build`'s subfolders, when it's opened | 16 ms, then 2 ms |
| The hidden folder in `~/ai` | under 1 ms |

So SC-002's second is no concern here. The rows still have to stay up while the reading happens: even one empty
drawing is a flash, and it would lose the sidebar's place.

A second one gave a menu the key ⌘⇧. as the keyboard sends it, with no window:

| Shortcut set as | ⌘⇧. runs it | Plain ⌘. runs it |
|---|---|---|
| `.` with ⌘ and ⇧ | Yes | No |
| `>` with ⌘ | Yes | No |

## Decisions

### The tree holds everything on disk; the outline leaves hidden items out

- **Why:** the tree would know a hidden item from a deleted one. Folders open inside a hidden folder stay open, and
  hiding or showing what's already been read needs no disk.
- *Rejected: keep dropping names as folders are read, and read again on each change.* Every open folder inside a hidden
  one would be forgotten, since the tree would call it gone.

### Hidden items join a folder's rows once they're ready

- A folder's rows wait until each listed subfolder has been read, so no chevron is ever wrong. When the ones still
  unread are hidden, the folder shows its other items meanwhile, and the hidden ones join when they've been read.
- **Why:** the sidebar never empties, the rule about chevrons holds, and it's all in `Outline`, tested with values.
- *Rejected: the app keeps the old rows until the new ones are ready.* It puts a decision in the app, and a second copy
  of the rows with it.
- *Rejected: always read hidden folders ahead.* Every window would read, and read again on every build, what it may
  never show.

### `.git` is known by its path, in one place

- `GitFiles.contains(_:)` is true for `.git` and anything below it, judged by the path as given and by where it leads,
  so a link with another name counts. It covers a `.git` that's a file.
- A folder it's true for is never listed: `FolderContents.closed`, beside `.loop`, is given without touching the disk.
- *Rejected: skip it only where folders are loaded.* Its parent would wait for it forever.
- *Not used: `FolderReader.gitFolder(holding:)`.* It says which project holds a file (#113), and doesn't change.

### The rest of the ways in go through what's already asked

- `FileFacts` gets a kind for git's files. Links, the Open dialog and files handed in all ask it, so the dialog dims
  them with no change of its own.
- Handed in, `.git` or a file inside it opens its project's window, where the page says so. That's the window a
  file in the project gets now.
- `SelectionPreview` checks first, whatever the way in, which covers Back and a restored window.

### The choice is an optional field in `WindowState`

- **Why:** stored state without it still reads. A required one would lose every open window on the first launch.

### The row at the top of the sidebar stays at the top

- "The same place" (User Story 1) can't mean the same distance down when rows come and go above. If the top row is
  itself going away, the next one that stays keeps its own place on the screen.
- It applies to every redraw, so files added on disk no longer push the sidebar along either.

### The menu item needs nothing special for the Open dialog

Tried on the screen, 2026-12-30: a throwaway app with ⌘⇧. in its menu, a window, and a dialog opened as Viewmaster opens
its own. The key was pressed as the keyboard presses it.

| In front | The menu item | The dialog |
|---|---|---|
| The app's window | Ran once | |
| The dialog | Didn't run | Showed its hidden files |

The dialog gets the key before the menus do.
