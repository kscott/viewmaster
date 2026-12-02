import Foundation

/// Decides what the main pane shows for the sidebar's selection (FR-016, FR-017, FR-019).
public enum SelectionPreview {

  // MARK: Public

  /// The window's pane: no folder open, the theme missing, or the selection's content.
  public static func content(
    for selection: FolderItem?,
    in root: URL?,
    reader: FolderReader,
    theme: Result<ThemeFiles, PaneProblem>,
  ) -> PaneContent {
    guard let root else {
      return .noFolderOpen
    }

    switch theme {
    case .success(let theme):
      return content(for: selection, in: root, reader: reader, theme: theme)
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
      return .noPreview(name: selection.name)
    }
  }

  // MARK: Private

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
    return .page(PageBuilder.page(fragment: fragment, folder: source.folder, theme: theme))
  }

  private static func problem(for error: FolderReadError, missingKind: PaneProblem.Kind) -> PaneProblem {
    let kind = error.cause == .missing ? missingKind : .unreadable(reason: error.reason)
    return PaneProblem(itemName: error.itemName, kind: kind)
  }

}
