# Data model: links between notes

All in `ViewmasterCore`. Values only; nothing here touches the disk except `FolderReader`.

## FileFacts

What the disk says about one path. Made by `FolderReader`; nil when nothing is there.

| Field | Rule |
|---|---|
| `url` | Spelled as the folder lists it, so `Plan.md` finds `plan.md` |
| `kind` | `folder`, `note`, `runnable` or `other`, judged after following a symlink. An app is `runnable`, a document that's a folder on disk (`.rtfd`) is `other` |

A note is what `FolderItem.kind` calls Markdown: the one check, so #80 changes both.

## LinkTarget

What clicking a link does. Replaces `LinkPolicy`.

| Case | When |
|---|---|
| `heading(id)` | A `#id` in the page showing, or in a link to the file showing |
| `top` | A link to the file showing with no heading, or an empty `#` |
| `show(item, heading?)` | A note or folder in the opened folder. The opened folder itself is a nil item |
| `newWindow(folder, selection?, heading?)` | A note or folder outside it |
| `openInApp(url)` | Any other file; web, mail and other apps' links |
| `showInFinder(url)` | `runnable` |
| `missing(url)` | Nothing there |

- The fragment and query come off before the disk is asked. If nothing has the shorter name, the name with
  its `?…` is tried.
- Inside or outside is judged by the path as written and by the canonical path.

## PageStart

Where a page starts: `top`, `place(offset, size)` or `heading(id)`. Used once, then dropped. A heading that
isn't there is the top.

## Trail

One window's history. Not stored.

| Field | Rule |
|---|---|
| `entries` | Each an item (nil for the opened folder) and the `PagePlace` and `TextSize` last read there |
| `current` | Where he is in `entries` |

- `visit` drops everything forward and adds an entry. Visiting what's current adds nothing, unless it's a jump
  inside the page.
- An entry reached with the arrow keys and left with them within `passingTime` (1 second) is replaced, not kept.
  Time comes in as a value.
- `leave(place, size)` fills in the current entry before moving.
- `back` and `forward` move; `canGoBack` and `canGoForward` say if they can.
- Opening another folder in the window starts it over.

## StatusLine

What the status bar shows, first that applies: `message(text)`, `link(text)`, `path([PathPart])`. Nothing with
no folder open.

- `PathPart`: a name and its URL, from the opened folder down to what's showing.
- A link's text is its web address, or for a file its path from the opened folder, or from home (`~/…`) outside
  it.
- A message goes when he points at another link or the page changes.

## Changed

- `RenderedPage.file`: the Markdown file; `folder` is derived from it.
- `WindowTitle`: the name alone. The path moves to `StatusLine`.
- `OpenFolders`: each window gets its own state back, two on one folder included. `LaunchPlan.open` carries
  windows rather than folders.
- `SelectionPreview`: a selected note shows from disk when the tree hasn't listed it. "Was removed" is only for
  what's gone from the disk.
- `InitialWindowFrame.minimumSize`: 750 wide.
