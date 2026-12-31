# Data model: hidden files on demand

## The window's choice

`WindowState.showsHiddenItems`, stored as an optional, absent meaning hidden.

- Kept with the window through quitting. A folder opened by name while its window is open starts as that window is.
- Changing it leaves the selection, place, text size, zoom and open folders alone.

## An item

`FolderItem` gains two facts:

| Fact | True when |
|---|---|
| Hidden | Its name starts with `.` |
| Git's | It's `.git`, inside it, or a link that leads there |

## A folder's contents

`FolderContents`, as read:

| Case | Meaning | Sidebar |
|---|---|---|
| `items` | Everything on disk, hidden included, sorted | The ones the choice lists |
| `unreadable` | As now | Padlock |
| `loop` | As now | U-turn |
| `closed` | New: git's, never read | Dimmed, no chevron |

**What's listed** is every item, or with hidden items hidden, every one that isn't hidden. The sidebar and a folder's
page of counts use the same answer. "Empty folder" and chevrons go by it too.

## A row

`OutlineRow` can be selected if it's the opened folder's, or an item that isn't git's. A row that can't be is dimmed,
skipped by the arrow keys and ignored by a click.

| Folder's subfolders | Rows shown under it |
|---|---|
| All the listed ones read | All its listed items |
| Only hidden ones unread | Its items that aren't hidden |
| One that isn't hidden unread | None yet, as now |

## What gets read

Folders on view and their listed subfolders, as now. Also the folders above the selection, listed or not, so that a
hidden note deleted from disk is known to be gone.

## Changing the choice

| Before | After |
|---|---|
| Reading an item that isn't hidden | Same page, same place, still selected |
| Reading a hidden item, then hiding | Same page, same place, nothing selected in the sidebar |
| The same, then showing | The item is selected, without the sidebar moving to it |
| A folder's page of counts | Counted again |
