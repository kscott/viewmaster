# Data model: Look and feel, the basics

Core values this feature adds or changes. All are `Equatable, Sendable`; none touches AppKit.

## OutlineRow (changed)

| Field | Change |
|---|---|
| `content` | New case `.folder(URL)`: the opened folder's own row, first in `Outline.rows`. |
| `depth` | The folder row is 0 and the tree's top level 1: the tree sits under the folder row, the sidebar's section heading (Ken, 2026-12-08, superseding A2). |
| `isExpanded` | Always true for the folder row. |
| `canHoldRows` | New: true for the folder row and a folder that opens; the outline view's expandable rows. |
| `item` | nil for the folder row, as for a note. |
| `id` | The folder's path for the folder row. The app maps it to `selection == nil`. |
| `Marker` | `.chevron` is the outline view's own disclosure, at the leading edge; `.cannotRead` and `.loop` stay at the trailing edge (Ken, 2026-12-08). |
| `isFolderRow` | New: true for `.folder`. |

## WindowState (changed)

| Field | Type | Rule |
|---|---|---|
| `place` | `PagePlace?` | New, optional so state stored by the current version still decodes. Set from the page's scroll reports; cleared when the selection changes to another file. |

`selection == nil` keeps meaning the opened folder's page; no row is highlighted for it.

## PagePlace (new)

Where Ken was in a file.

| Field | Type | Rule |
|---|---|---|
| `file` | `URL` | The file shown when the offset was reported. |
| `offset` | `Double` | Points from the top, ≥ 0; a negative or non-finite report is stored as 0. |

`offset(for file: URL?) -> Double?`: the offset when `file` is this place's file, nil otherwise.

## WindowTitle (new)

`text(root: URL, selection: URL?) -> String`: the root's name, the folders down to the
selection, and the selection's name with its extension, joined with ` › `; the root's name for
nil. The selection is always inside the root: a window shows only its own folder.

## SidebarSymbol (new)

`name(for item: FolderItem) -> String`: a system symbol name. `folder` for folders; a fixed
extension table for files (research R4), case-insensitive; `doc` otherwise. Independent of
`FileKind` (render kind), on purpose.

## Theme (changed)

| Field | Type | Rule |
|---|---|---|
| `accent` | `ThemeColor` | Viewmaster's accent, used under Multicolor: the system's Red accent, measured from `controlAccentColor`: `#e0383e` light, `#ff5257` dark (Ken, 2026-12-08: the icon's deep red `#7a0c12` was "pretty sinister in dark mode" and "very dark blood red in light mode"; the system's Red looked better than a hand-picked one). |

`ThemeColor` and `RGBColor` are plain component values (0…1 red, green, blue); the app turns them
into `NSColor`.

## Outline (changed functions)

- `rows(tree:expanded:)`: the folder row first, then the tree one level under it.
- `clicked(_:state:holdingCommand:)`: the folder row selects nil; ⌘-click on it is a no-op.
- `toggled(_:state:)` (new): a disclosure click: expands or collapses a folder that can expand;
  the selection doesn't change.
- `key(_:state:rows:)`: up, down and left reach the folder row (research R2).
- `children(of:in:)` (new): the rows directly inside a row (the folder row alone for nil), for
  the outline view's data source.
