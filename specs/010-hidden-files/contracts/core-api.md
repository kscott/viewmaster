# Contract: Core API

Shapes, not final code. Rules are in [data-model.md](../data-model.md).

```swift
/// Whether a path is git's own: `.git`, or anything inside it.
public enum GitFiles {
  static func contains(_ url: URL) -> Bool
}

public struct FolderItem {
  var isHidden: Bool
  /// By its own path or its target's.
  var isGitFile: Bool
}

public enum FolderListing {
  /// Everything in a folder, subfolders first, each group in Finder's name order.
  static func items(from entries: [FolderEntry]) -> [FolderItem]
  /// The ones a window lists.
  static func listed(_ items: [FolderItem], showingHidden: Bool) -> [FolderItem]
}

public enum FolderContents { case closed }

public struct WindowState { var showsHiddenItems: Bool }

public struct OutlineRow {
  enum Marker { case closed }
  /// Whether a click or an arrow key can land on it. A row that can't be selected is dimmed.
  var canSelect: Bool
}

public enum Outline {
  static func rows(tree: FolderTree, expanded: Set<URL>, showingHidden: Bool) -> [OutlineRow]
}

public enum SelectionPreview {
  static func content(for: URL?, form: PageID.Form, showingHidden: Bool, in: FolderTree?, …) -> PaneContent
}

extension PaneContent {
  /// Whether it's a folder's counts, which change with what's listed.
  var countsItems: Bool
}

extension FileFacts { enum Kind { case gitFile } }
public enum LinkTarget { case gitFile(URL) }
extension PaneProblem { enum Kind { case gitFile } }
extension StatusLine { static var gitFile: String }
```

**The words**, in the status bar and on the page alike: "Viewmaster doesn’t show what’s inside “.git”".

## Tests that define it

- **`GitFiles`**: `.git`; a file deep inside; in capitals; `.github` and `.gitignore` aren't; `notes.git` isn't.
- **`FolderItem`**: a hidden name; a link called something else that leads into `.git`.
- **`FolderListing`**: everything kept and sorted; hidden left out; hidden folders among the folders and hidden files
  among the files.
- **`FolderTree`**: a hidden item isn't gone; `.git` is closed though it can't be read; a window opened on `.git`
  itself.
- **`Outline`**: hidden left out, then shown; other rows stay while hidden folders are unread; an unread hidden folder
  holds nothing up while hidden; no chevron on a folder holding only hidden items, and one when they show; "Empty
  folder" the same; open folders inside a hidden one come back; a click on `.git`; up and down past it, at the end of
  the list too; a `.git` file; the folders above a hidden selection are read.
- **`WindowState`**: stored and read back; state stored before this; nothing else changes with it.
- **`SelectionPreview`**: counts both ways; a hidden note deleted from a folder the sidebar never listed; `.git`, a file
  inside it, and a link to it.
- **`FileFacts`, `LinkTarget`, `OpenDialogChoice`, `OpenRequest`, `StatusLine`**: `.git` and a file inside it; other hidden
  files as before.
