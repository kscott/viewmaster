import Foundation

/// Decides what the main pane shows for the sidebar's selection (FR-016, FR-017, FR-019).
public enum SelectionPreview {

  // MARK: Public

  /// The window's pane: no folder open, the theme missing, or the sidebar selection's content.
  public static func content(
    for selection: URL?,
    in tree: FolderTree?,
    reader: FolderReader,
    theme: Result<ThemeFiles, PaneProblem>,
  ) -> PaneContent {
    guard let tree else {
      return .noFolderOpen
    }

    switch theme {
    case .success(let theme):
      return selected(selection, in: tree, reader: reader, theme: theme)
    case .failure(let problem):
      return .problem(problem)
    }
  }

  /// `selection` nil means the opened folder itself (spec clarification 2).
  public static func content(
    for selection: FolderItem?,
    in root: URL,
    reader: FolderReader,
    theme: ThemeFiles,
  ) -> PaneContent {
    guard let selection else {
      return folderContent(root, isRoot: true, reader: reader, theme: theme)
    }

    switch selection.kind {
    case .folder:
      return folderContent(selection.url, isRoot: false, reader: reader, theme: theme)
    case .file(.markdown):
      return page(for: selection.url, reader: reader, theme: theme)
    case .file:
      if let fragment = TextFileTrial.fragment(for: selection.url, reader: reader) {
        return .page(PageBuilder.page(fragment: fragment, file: selection.url, theme: theme))
      }
      return .noPreview(name: selection.name)
    }
  }

  // MARK: Private

  /// A selection the tree knows is gone says so; one it hasn't read far enough to find waits;
  /// one that loops back is named, not followed.
  private static func selected(
    _ selection: URL?,
    in tree: FolderTree,
    reader: FolderReader,
    theme: ThemeFiles,
  ) -> PaneContent {
    guard let selection else {
      return content(for: nil, in: tree.root, reader: reader, theme: theme)
    }

    let name = selection.lastPathComponent
    if case .loop(let ancestorName) = tree.contents(of: selection) {
      return .problem(PaneProblem(itemName: name, kind: .unreadable(reason: "It loops back to “\(ancestorName)”.")))
    }

    // What the sidebar doesn't list may still be there: a link leads into folders not read yet, or to a
    // hidden note.
    guard let item = tree.item(at: selection) ?? reader.item(at: selection) else {
      // The opened folder itself gone or unreadable says so, rather than "missing" for the item.
      switch tree.contents(of: tree.root) {
      case .unreadable:
        return content(for: nil, in: tree.root, reader: reader, theme: theme)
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

    return content(for: item, in: tree.root, reader: reader, theme: theme)
  }

  private static func folderContent(
    _ folder: URL,
    isRoot: Bool,
    reader: FolderReader,
    theme: ThemeFiles,
  ) -> PaneContent {
    let entries: [FolderEntry]
    do {
      entries = try reader.entries(in: folder)
    } catch {
      return .problem(problem(for: error, missingKind: isRoot ? .folderMissing : .missing))
    }

    switch FolderLanding(items: FolderListing.items(from: entries), folderName: folder.lastPathComponent) {
    case .file(let landingPage):
      return page(for: landingPage, reader: reader, theme: theme)
    case .placeholder(let name, let folderCount, let fileCount):
      return .folderPlaceholder(name: name, folderCount: folderCount, fileCount: fileCount)
    }
  }

  private static func page(for file: URL, reader: FolderReader, theme: ThemeFiles) -> PaneContent {
    let text: String
    do {
      text = try reader.text(of: file)
    } catch {
      return .problem(problem(for: error, missingKind: .missing))
    }

    let source = MarkdownSource(text: text, file: file)
    let fragment = MarkdownRenderer.html(from: source)
    return .page(PageBuilder.page(fragment: fragment, file: file, theme: theme))
  }

  private static func problem(for error: FolderReadError, missingKind: PaneProblem.Kind) -> PaneProblem {
    let kind = error.cause == .missing ? missingKind : .unreadable(reason: error.reason)
    return PaneProblem(itemName: error.itemName, kind: kind)
  }

}
