import Foundation

/// Decides what the main pane shows for the sidebar's selection (FR-016, FR-017, FR-019).
public enum SelectionPreview {

  // MARK: Public

  /// The window's pane: no folder open, the theme missing, or the sidebar selection's content, as its
  /// page or its source. A folder's counts take in hidden items only when the sidebar lists them. `password` is
  /// what he gave for the selection, a PDF that takes one. Reads and renders, so it's called off the main thread.
  public static func content(
    for selection: URL?,
    form: PageID.Form = .page,
    showingHidden: Bool = false,
    password: String? = nil,
    in tree: FolderTree?,
    reader: FolderReader,
    theme: Result<ThemeFiles, PaneProblem>,
  ) -> PaneContent {
    guard let tree else {
      return .noFolderOpen
    }

    switch theme {
    case .success(let theme):
      let maker = FilePage(reader: reader, theme: theme, password: password)
      return selected(selection, form: form, showingHidden: showingHidden, in: tree, maker: maker)

    case .failure(let problem):
      return .problem(problem)
    }
  }

  // MARK: Internal

  /// `selection` nil means the opened folder itself (spec clarification 2).
  static func content(
    for selection: FolderItem?,
    form: PageID.Form = .page,
    showingHidden: Bool = false,
    in root: URL,
    maker: FilePage,
  ) -> PaneContent {
    guard let selection else {
      return folderContent(root, form: form, showingHidden: showingHidden, isRoot: true, maker: maker)
    }

    switch selection.kind {
    case .folder:
      return folderContent(selection.url, form: form, showingHidden: showingHidden, isRoot: false, maker: maker)
    case .file(let kind):
      return maker.content(of: selection.url, kind: kind, id: PageID(item: selection.url, form: form))
    }
  }

  // MARK: Private

  /// A selection the tree knows is gone says so; one it hasn't read far enough to find waits;
  /// one that loops back is named, not followed. Git's own is refused first, whatever led to it.
  private static func selected(
    _ selection: URL?,
    form: PageID.Form,
    showingHidden: Bool,
    in tree: FolderTree,
    maker: FilePage,
  ) -> PaneContent {
    let shown = selection ?? tree.root
    if [shown, maker.reader.resolvedURL(of: shown)].contains(where: GitFiles.contains) {
      return .problem(PaneProblem(itemName: shown.lastPathComponent, kind: .gitFile))
    }

    guard let selection else {
      return content(for: nil, form: form, showingHidden: showingHidden, in: tree.root, maker: maker)
    }

    let name = selection.lastPathComponent
    if case .loop(let ancestorName) = tree.contents(of: selection) {
      return .problem(PaneProblem(itemName: name, kind: .unreadable(reason: "It loops back to “\(ancestorName)”.")))
    }

    // What the sidebar doesn't list may still be there: a link leads into folders not read yet, or to a
    // hidden note.
    guard let item = tree.item(at: selection) ?? maker.reader.item(at: selection) else {
      // The opened folder itself gone or unreadable says so, rather than "missing" for the item.
      switch tree.contents(of: tree.root) {
      case .unreadable:
        return content(for: nil, in: tree.root, maker: maker)
      case nil:
        return .notReadYet
      default:
        // Named by the outermost part that's gone: a deleted folder, not the note inside it.
        guard let gone = tree.outermostGone(selection) else {
          return .notReadYet
        }

        return .problem(PaneProblem(itemName: gone.lastPathComponent, kind: .missing))
      }
    }

    return content(for: item, form: form, showingHidden: showingHidden, in: tree.root, maker: maker)
  }

  private static func folderContent(
    _ folder: URL,
    form: PageID.Form,
    showingHidden: Bool,
    isRoot: Bool,
    maker: FilePage,
  ) -> PaneContent {
    let entries: [FolderEntry]
    do {
      entries = try maker.reader.entries(in: folder)
    } catch {
      return .problem(PaneProblem(error, missingKind: isRoot ? .folderMissing : .missing))
    }

    let items = FolderListing.listed(FolderListing.items(from: entries), showingHidden: showingHidden)
    switch FolderLanding(items: items, folderName: folder.lastPathComponent) {
    case .file(let landingPage, let kind):
      return maker.content(of: landingPage, kind: kind, id: PageID(item: folder, form: form))
    case .placeholder(let name, let folderCount, let fileCount):
      return .folderPlaceholder(name: name, folderCount: folderCount, fileCount: fileCount)
    }
  }

}
