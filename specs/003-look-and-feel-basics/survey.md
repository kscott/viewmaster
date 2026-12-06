# Survey: Look and feel, the basics

Two agents, 2026-12-05, against `issue-75` at `4863f37`. Line numbers are as of that commit.

## What exists

- **Sidebar.** A flat SwiftUI `List(.sidebar)` inside AppKit's `NSSplitViewController`
  (`SidebarView.swift:25`, `FolderSplitViewController.swift:29`). Indent drawn by hand
  (`SidebarLayout.indent = 16`, `iconColumn = 22`, `SidebarView.swift:216-220`); icon framed at
  16 pt (`:97`), markers in fixed fonts (`:121,132`). Ignores the Sidebar icon size setting.
- **Rows.** Core's `OutlineRow` (item or note, `depth`, `isExpanded`, trailing `Marker`:
  `.none/.chevron/.cannotRead/.loop`, `OutlineRow.swift:4-84`; `id` is the path string) from
  `Outline.rows/clicked/key/foldersToLoad` (`Outline.swift:21-81`). Rows start at the root's
  children: the opened folder has no row. `clicked` always selects and expands (`:40-52`).
- **Selection.** `WindowState.selection: URL?`; `nil` already means the opened folder's page
  (`WindowState.swift:24`, `SelectionPreview.swift:27,58`). The List's highlight is a second
  value, `FolderWindowModel.highlightedPath`, put back after each event (#21 workaround,
  `FolderWindowModel.swift:31-84`).
- **Icons.** Decided in the view: `item.isFolder ? "folder" : "doc.text"`, `.secondary`
  (`SidebarView.swift:89-90`) — a decision that leaked out of Core. `FileKind`
  (`FileKind.swift:4-71`) is about rendering: images, `.xlsx`, `.txt`, `.html` are all `.other`.
- **Markers.** Padlock and U-turn styled in the view (`:119-134`); `LinkBadge` colors tuned
  against gray icons (#28, `:146-168`).
- **Title.** `FolderWindowModel.title` is the folder name (`:55-57`), set once in
  `FolderWindowController.showFolder` (`:87-95`) with `representedURL` = the folder. Nothing
  observes selection. Toolbar: `.unified`, `.fullSizeContentView`, items `[.flexibleSpace,
  .toggleSidebar, .sidebarTrackingSeparator]` (`:17-24, 66-68`).
- **Path walk.** `FolderTree.ancestors(of:under:)` (private, `FolderTree.swift:110-122`),
  `listedFolders(above:)`, `item(at:)`, `key()`.
- **Settings.** Already a `Form` with one `LabeledContent`, fixed 480 wide, no
  `.formStyle(.grouped)` (`SettingsView.swift:13-29`); chooser uses `runModal` (`:41`).
- **Restore.** `WindowState` (synthesized `Codable`) stored as `OpenFolders` JSON under
  `openFolders` in `UserDefaults` (`AppDelegate.swift:82, 208-218`), rebuilt on every state
  change; writes stop once `isTerminating` is set (`:48,209`). No scroll is recorded anywhere:
  no JS→Swift message handler; `PageCoordinator` keeps scroll only across in-place updates
  (`PageView.swift:54-67`, `viewmaster.js:59`).
- **Extensions.** Names come straight from `contentsOfDirectory` (`FolderReader.swift:19`):
  FR-005 already holds in Core; only the new title builder must keep it.

## Seams

1. **Sidebar symbol (FR-002)** — Core. A new mapping from item kind and extension to a symbol
   name, plain page as fallback. Separate from `FileKind`: icon kind and render kind look alike
   but mean different things (comment says so). Growing `FileKind` instead would change
   `SelectionPreview` and Quick Look routing, out of scope. Decision log 2026-12-02 puts sidebar
   look choices in `Theme` as values handed to the view (`ARCHITECTURE.md:150-155`); `Theme`
   holds only stylesheets today.
2. **Folder row (FR-003)** — Core. A new `OutlineRow.Content` case (or separate value) that
   `Outline.rows` emits first, with its id mapped to `selection == nil` both ways, or
   `listDidHighlight` and the put-back fight. Core must define it under ⌘-click (no-op),
   `.up` from `nil` (today selects the last row, `Outline.swift:66`, `OutlineSpec.swift:217`)
   and `.left` at depth 0.
3. **Chevron (FR-004)** — Core gets `Outline.toggled(_:state:)` beside `clicked`; the row gets a
   separate hit target. `Marker` moves from trailing to leading; padlock and U-turn sit where the
   chevron would be (`docs/spec.md:34`).
4. **Title (FR-007)** — Core pure function of root, selection and tree: `Notes › a › b.md`,
   folder name for `nil`, a rule for a gone selection. Expose the `FolderTree` ancestor walk.
   App observes selection (e.g. `withObservationTracking`) and re-sets `window.title`. Check
   whether AppKit truncates titles in the middle on its own. Open for the plan: does
   `representedURL` follow the file (proxy icon, ⌘-click path menu)?
5. **Scroll (FR-011, FR-014)** — JS reports position through a `WKScriptMessageHandler`;
   restore after `didFinish`, only on a new `documentID` (an in-place update already keeps it);
   Core decides the clamp for a shrunk or missing note. Stored per window in `WindowState`.
6. **Settings (FR-010)** — `.formStyle(.grouped)` and sizing on the existing form.

## Traps

- **Codable migration.** A non-optional field on `WindowState` makes old stored data fail to
  decode, and `OpenFolders(stored:)` turns that into no windows (`OpenFolders.swift:18-20`):
  every window lost on the first launch after the update. New fields optional or a custom
  decoder, with a test that decodes the old shape.
- **⌘Q.** Scroll must be stored as it changes (throttled) or flushed before `isTerminating`.
- **Multicolor accent.** The app declares no accent color (no `NSAccentColorName`, no asset
  catalog under SwiftPM), so the "app's own accent" edge case has nothing to fall back on.
- **Fixed constants.** `SidebarNoteRow` layout constants (`SidebarView.swift:210`) and
  `LinkBadge` colors need revisiting (FR-006).

## Decisions this touches

- **`NSOutlineView` (backlog, `ARCHITECTURE.md:244-250`)** says to weigh it in this spec.
  FR-001 (system row sizes), FR-004 (leading disclosure with its own click) and the #21
  highlight workaround all come free with it; Ken's bar is "when SwiftUI fights standard
  behavior, use the AppKit component". Core's `Outline`/`OutlineRow` survive either way; only
  `SidebarView` and `highlightedPath` change. Needs a decision-log entry.
- **#38** — FR-002 settles its icon half; its glass half rests on this spec's assumption.
- **Decision 2026-12-02 "A theme is the whole look"** — symbol and color choices live in
  `Theme`.
- **Backlog items marked "for the Look and feel spec" but not in it:** new windows don't
  cascade (`ARCHITECTURE.md:252`); Settings' folder chooser is app-modal.
- Untouched: #35 (own look), #39 (fixed panels), #34 (full screen).

## Tests to change or add

`OutlineSpec` (folder row in `rows`, `.up`/`.left`, chevron toggle), `OutlineRowSpec` (new
case), a new `<SidebarSymbol>Spec`, `ThemeSpec` if `Theme` grows, `WindowStateSpec` and
`OpenFoldersSpec` (round-trip with scroll, old-shape decode), a new title spec, a new scroll
clamp spec.
