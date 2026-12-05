# Data Model: 001 Folder + Render

All types are in `ViewmasterCore` unless marked **App**. Values are `Sendable` and `Equatable`;
anything stored is `Codable`. Paths are file `URL`s, standardized.

## Folder contents

### FolderEntry
One raw item as the file system reports it. Produced by `FolderReader`, consumed by
`FolderListing`. Holds no decisions.

| Field | Type | Notes |
|---|---|---|
| `url` | URL | Location inside the opened folder (not resolved) |
| `name` | String | File name as on disk |
| `isFolder` | Bool | After following a symlink |
| `resolvedURL` | URL | Symlinks followed; equals `url` otherwise |

### FolderItem
An item as the sidebar shows it.

| Field | Type | Notes |
|---|---|---|
| `url`, `name` | URL, String | From the entry |
| `kind` | `.folder` or `.file(FileKind)` | `FileKind(fileName:)` for files |
| `resolvedURL` | URL | For loop detection |

### FolderListing (pure)
`items(from entries: [FolderEntry]) -> [FolderItem]`
- Drops names starting with `.` (FR-006).
- Folders first, then files; each group by `localizedStandardCompare` (FR-005).

### FolderContents
What one folder holds once read: `.items([FolderItem])`, `.unreadable(reason: String)`, or
`.loop(ancestorName: String)`. An empty `.items` is an empty folder.

### FolderTree
The loaded part of one opened folder.

| Field | Type | Notes |
|---|---|---|
| `root` | URL | The opened folder |
| `contents` | `[URL: FolderContents]` | Only folders that have been read |

- `replacingContents(of: URL, with: FolderContents) -> FolderTree`: used on first expand and on
  every watched change.
- `contents(of:)`: nil means not read yet.
- Loop rule: listing a folder whose `resolvedURL` equals an ancestor's resolved URL yields
  `.loop`.

### FolderReader (edge)
FileManager adapter. `entries(in: URL) throws -> [FolderEntry]` and
`text(of: URL) throws -> String` (UTF-8; anything else throws "isn't UTF-8 text"). Errors carry
the item name and a plain reason. Tested against files it creates in a temp folder; no protocol
until a second implementation is needed.

## Sidebar

### OutlineRow
`item: FolderItem`, `depth: Int`, `isExpanded: Bool`, `marker`: `.chevron` (a folder with
something in it; the only rows that open), `.none` (files, empty folders), `.cannotRead`
(unreadable folders; a padlock in the chevron's gray, Ken 2026-12-05, replacing the red circled X of 2026-12-02),
`.loop(targetName:)` (folders that loop back; a U-turn arrow, the tooltip naming the target, Ken
2026-12-05). `FolderItem.isLink` (from `FolderEntry.isLink`, the item itself a symlink) puts
Finder's link badge on the row's icon. Plus a `note` row in place
of the opened folder's items: "Empty folder" or "Can't read…".

### Outline (pure)
- `rows(tree: FolderTree, expanded: Set<URL>) -> [OutlineRow]`: depth-first over expanded
  folders. A folder's items show only once it and each of its subfolders have been read, so
  every marker is right when first drawn and never changes afterward (Ken, 2026-12-02).
- `clicked(_ row: OutlineRow, state: WindowState) -> WindowState`: selects; a folder that opens
  also expands, and clicking it again while selected and expanded collapses it (FR-007).
- `key(_ key: OutlineKey, state: WindowState, rows: [OutlineRow]) -> WindowState` for `.up`,
  `.down`, `.right` (expand), `.left` (collapse, else select the parent) (FR-008).
- `foldersToLoad(state:tree:) -> [URL]`: the opened folder and every folder on view, or once
  read, their subfolders: two levels ahead, so a click opens at once. The app reads them on a
  background task.

## Window

### OpenFolders
Codable; the folders whose windows are open, in order, and each one's `WindowState`. Kept in
`UserDefaults` (**App** storage, never the folder). The app rebuilds it from its windows
whenever one opens, changes or closes (revised in T040 from `opening`/`closing`/`updating`
operations, so the windows stay the only list); closing the last window stores it empty.
`folders`, `state(for:)` (the first window's, if two show a folder; fresh if none),
`init(stored:)` and `stored` (unreadable data reads as no windows).

### WindowState
Codable; one per open folder, kept in `OpenFolders`.

| Field | Type | Default |
|---|---|---|
| `selection` | URL? | nil → the top folder is shown (clarification 2) |
| `expanded` | Set<URL> | empty |
| `sidebarWidth` | Double | 240 |
| `isSidebarVisible` | Bool | true |

- `reconciled(with: FolderTree) -> WindowState`: drops expanded folders that no longer exist in
  loaded contents; keeps `selection` even when gone, so the pane can say so (US3.3).

## Main pane

### PaneContent
What the main pane shows. Every case that isn't a page names its item (constitution V).

| Case | Shown when |
|---|---|
| `.page(RenderedPage)` | A Markdown file, or a folder's README/index |
| `.folderPlaceholder(name:, folderCount:, fileCount:)` | A folder with neither (FR-016) |
| `.noPreview(name:)` | A file that isn't Markdown: "No preview available" (FR-017) |
| `.problem(PaneProblem)` | Something couldn't be shown |
| `.noFolderOpen` | The empty window |

### PaneProblem
`itemName: String` and `kind`: `.unreadable(reason:)`, `.missing` (deleted or moved),
`.folderMissing` (the opened folder itself), `.emptyFolder`, `.themeMissing(file:)`.

### SelectionPreview (decision)
`content(for selection: URL?, tree: FolderTree, reader: FolderReader, theme: ThemeFiles) ->
PaneContent`. Nil selection means the top folder. Folder → `FolderLanding`. Markdown → read,
render, build page. Other → `.noPreview`. Read failures → `.problem`.

### FolderLanding (pure)
`landing(for items: [FolderItem], folderName: String) -> .file(URL) | .placeholder(name, folders,
files)`. `README.md` before `index.md`, matching case-insensitively, any Markdown extension from
`FileKind` (FR-016).

## Rendering

### MarkdownSource
`text: String`, `folder: URL` (the file's folder, for includes and images).

### RenderSettings
Marked's Apex profile. Static `.marked`. Produces a C `apex_options` for one call, keeping the
`base_directory` C string alive for that call. Fields per research R2, each tested.

### MarkdownRenderer
`html(from: MarkdownSource, settings: RenderSettings = .marked) -> String`: Apex's body fragment,
unchanged.

### Theme
`name`, and the resource files: stylesheet, light and dark syntax sheets, script. Static
`.github`. One value for now (spec open question 3 stays open).

### ThemeFiles
The locations of the theme's files and the page's own `viewmaster.css` and `viewmaster.js`,
found in a directory passed in, or inside Core's resource bundle beside the `resources` URL the
app passes in (research R4). Fails with `PaneProblem` `.themeMissing`, naming the missing file.

### FolderReadError
`itemName` and `cause`: `.missing`, `.permissionDenied`, `.notText`, `.other(description:)`;
`reason` is the sentence for the window. `SelectionPreview` maps `.missing` to the pane's
missing kinds and everything else to `.unreadable(reason:)`.

### PageBuilder (pure)
`page(fragment: String, folder: URL, theme: ThemeFiles) -> RenderedPage`.

### RenderedPage
`html: String` (complete document: CSP meta, `<base href>` of `folder`, theme CSS and JS linked by `file:` URL,
`<body class="normal"><div id="wrapper">fragment</div>`), and `fragment: String` for in-place
updates.

## Launch and links

### LaunchPlan (pure)
Runs once at `didFinishLaunching` (research R8). Inputs: `handedIn: [URL]`,
`previouslyOpen: [URL]` (from `OpenFolders`), `defaultFolder: URL?`, `defaultFolderExists:
Bool`. Result:

| Result | When |
|---|---|
| `.open([URL])` | Folders were handed in |
| `.open(previouslyOpen)` | Nothing handed in, and windows were open at the last ⌘Q |
| `.open([default])` | Neither, and the default folder exists |
| `.reportMissingDefault(URL)` | The default is set but gone: tell Ken, then open Settings |
| `.askForFolder` | No default set: Open dialog; cancel leaves the empty window |

### LinkPolicy (pure)
`action(for url: URL, pageURL: URL) -> .allowInPage | .openExternally | .ignore`. Fragment on the
same page → allow. `http`, `https`, `mailto` → open externally. Anything else → ignore.
