# Survey: Hidden files on demand

**Date**: 2026-12-30 | **Spec**: [spec.md](spec.md)

**In short:** hiding is one line today, but it's applied as a folder is read, so the app can't tell a hidden item from
a deleted one. Moving that choice to where the sidebar's rows are made is the heart of the work. The real risk is the
sidebar going blank for a moment when hidden items are first shown.

Read from the code; nothing was built or run. What's inferred says so.

## What exists

- **The rule.** `FolderListing.items(from:)` drops names starting with `.`. `FolderTree.read` calls it for the sidebar and
  `SelectionPreview.folderContent` calls it, on its own fresh read, for a folder's page and its counts.
- **A hidden item's page already works.** A link to a hidden note shows it with nothing selected in the sidebar:
  `SelectionPreview` asks the disk for what the tree doesn't list. "The page stays" rests on this.
- **Per-window memory.** `WindowState` is stored on every change. Fields added later (`place`, `textSize`, `zoom`) are
  optional, so older stored state still reads.
- **Clicks and arrow keys are Core's.** `Outline.clicked` and `Outline.key` decide them, and AppKit's own selection is
  vetoed. `key` already skips rows that can't be selected.
- **The menu pattern.** `ShowSourceItem`: a small view on `FrontFolderWindow`, in the View menu's replaced sidebar group.

## Where it lands

- **`FolderTree` holds everything on disk; `Outline` applies the window's choice.** Then "gone" means gone, folders open
  inside a hidden folder survive hiding, and showing folders already read needs no disk.
- **One listing for the sidebar and the folder's page**, taking the choice, so the counts match by construction.
- **`WindowState`** gets the choice, as an optional field.
- **`OutlineRow` says whether it can be selected.** It replaces the test inside `Outline.key`, guards
  `Outline.clicked`, and dims the row. `SidebarCells` only reads it, for the icon as well as the name.
- **One rule in Core for "is, or is inside, `.git`"**, used by the sidebar, links and the page. `FolderReader.gitFolder`
  answers a different question, which project holds a file, and stays as it is (#113).

## What the planner needs to know

- **A folder's rows wait until all its subfolders are read** (`Outline.rows`, so no chevron is ever wrong). Turn hidden
  items on and the top folder suddenly has unread subfolders, so the whole sidebar would empty until they're read, then
  again a level down. FR-006 and SC-002 rule that out. Either the old rows stay until the new ones are ready, or
  hidden folders are always read ahead, which costs every window reads it may never use.
- **`.git` has to be left out of reading ahead, inside `Outline.unread`.** Skipped only where folders are loaded, its
  parent would wait for it forever.
- **Chevrons and "Empty folder" go by what's listed.** Otherwise a folder holding only `.DS_Store` opens onto nothing.
- **A required field in `WindowState` would lose every open window on upgrade.** `OpenFolders` treats stored data it
  can't read as no windows.
- **A deleted hidden note could leave the page blank.** With the tree holding everything, a hidden folder that was never
  read makes the answer "not read yet", and nothing would read it.
- **"The same place" in the sidebar** needs a meaning when rows are added above what he's looking at: the row at the
  top stays at the top.
- **While a hidden page shows with nothing selected**, an arrow key goes to the first or last row, as it does today.

## Risks

- **⌘⇧. with the Open dialog in front.** The menu item acts on the main window, which is still the one behind the
  dialog, so it may take the shortcut from the dialog. Reading can't settle it: try it in a build before anything is
  built on it. Settings' folder chooser has the same question.
- **Big hidden folders.** `.build` is read two levels deep, and again as builds change it. Measure in this project.
- **`.git` can be reached without the sidebar.** The Open dialog, a file handed in from Finder, Back and a restored
  window can all lead inside it, and nothing stops them today. The spec settles only links.

## Tests

- **Change:** `FolderListingSpec` and `FolderTreeSpec`, which expect dot names dropped on reading.
- **Extend:** the specs for `Outline`, `OutlineRow`, `WindowState` (older stored state), `SelectionPreview`, `LinkTarget`,
  `StatusLine`, `OpenDialogChoice`, `OpenRequest`, and the sidebar's cells and controller.
- **New:** the menu item, as an extension of `ViewmasterAppSpec`.
- `TestWindow.clickRow` waits for the row it clicked to be selected, so clicking `.git` needs another way.
- The Open dialog can't be tested with the helpers there are; it's for the live review.

## Open issues it touches

- **#81**, telling Ken a note was deleted: the blank page above is on the same path. Fix it without settling how he's told.
- **#133**, VoiceOver: dimming can't be heard, so `.git` needs to be spoken as unavailable.
- **#48**, the Inspector: anything about git status belongs there.

## Settled by Ken, 2026-12-30, after reading this

- A folder's page of counts updates when hidden items are shown or hidden, to match the sidebar.
- `.git` and everything in it is dimmed in the Open dialog. Reached any other way, the page says Viewmaster doesn't show
  what's inside.
