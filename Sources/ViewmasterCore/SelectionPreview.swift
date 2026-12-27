import Foundation

/// Decides what the main pane shows for the sidebar's selection (FR-016, FR-017, FR-019).
public enum SelectionPreview {

  // MARK: Public

  /// The window's pane: no folder open, the theme missing, or the sidebar selection's content, as its
  /// page or its source. Reads and renders, so it's called off the main thread.
  public static func content(
    for selection: URL?,
    form: PageID.Form = .page,
    in tree: FolderTree?,
    reader: FolderReader,
    theme: Result<ThemeFiles, PaneProblem>,
  ) -> PaneContent {
    guard let tree else {
      return .noFolderOpen
    }

    switch theme {
    case .success(let theme):
      return selected(selection, form: form, in: tree, maker: FilePage(reader: reader, theme: theme))
    case .failure(let problem):
      return .problem(problem)
    }
  }

  // MARK: Internal

  /// `selection` nil means the opened folder itself (spec clarification 2).
  static func content(
    for selection: FolderItem?,
    form: PageID.Form = .page,
    in root: URL,
    maker: FilePage,
  ) -> PaneContent {
    guard let selection else {
      return folderContent(root, form: form, isRoot: true, maker: maker)
    }

    switch selection.kind {
    case .folder:
      return folderContent(selection.url, form: form, isRoot: false, maker: maker)
    case .file(let kind):
      return maker.content(of: selection.url, kind: kind, id: PageID(item: selection.url, form: form))
    }
  }

  // MARK: Private

  /// A selection the tree knows is gone says so; one it hasn't read far enough to find waits;
  /// one that loops back is named, not followed.
  private static func selected(
    _ selection: URL?,
    form: PageID.Form,
    in tree: FolderTree,
    maker: FilePage,
  ) -> PaneContent {
    guard let selection else {
      return content(for: nil, form: form, in: tree.root, maker: maker)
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

    return content(for: item, form: form, in: tree.root, maker: maker)
  }

  private static func folderContent(
    _ folder: URL,
    form: PageID.Form,
    isRoot: Bool,
    maker: FilePage,
  ) -> PaneContent {
    let entries: [FolderEntry]
    do {
      entries = try maker.reader.entries(in: folder)
    } catch {
      return .problem(PaneProblem(error, missingKind: isRoot ? .folderMissing : .missing))
    }

    switch FolderLanding(items: FolderListing.items(from: entries), folderName: folder.lastPathComponent) {
    case .file(let landingPage):
      return maker.content(of: landingPage, kind: .markdown, id: PageID(item: folder, form: form))
    case .placeholder(let name, let folderCount, let fileCount):
      return .folderPlaceholder(name: name, folderCount: folderCount, fileCount: fileCount)
    }
  }

}
