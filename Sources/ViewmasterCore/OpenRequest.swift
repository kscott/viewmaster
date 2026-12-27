import Foundation

/// Decides which window shows something asked for by name: one already open on its folder, or a new
/// one (#106).
public enum OpenRequest: Equatable, Sendable {
  /// Show `item` in the open window at this place in the list.
  case show(item: URL, inWindow: Int)

  case newWindow(OpenFolders.Window)

  // MARK: Lifecycle

  /// `asked` is the window that would show it by itself; `openFolders` are the open windows' folders,
  /// front to back. A file goes to a window only when the folder it would open is that window's root, not
  /// when it's further down (Ken, 2026-12-26). A folder always gets a window of its own.
  public init(_ asked: OpenFolders.Window, openFolders: [URL]) {
    let folder = FolderTree.key(asked.folder)

    guard
      let file = asked.state.selection,
      let index = openFolders.firstIndex(where: { FolderTree.key($0) == folder })
    else {
      self = .newWindow(asked)
      return
    }

    // Built down from the open folder, so it's spelled as that window's sidebar spells it.
    let names = file.pathComponents.dropFirst(asked.folder.pathComponents.count)
    self = .show(item: names.reduce(openFolders[index]) { $0.appendingPathComponent($1) }, inWindow: index)
  }

  // MARK: Public

  /// The window that would show `url` by itself, handed in from Finder, the Dock or the command line.
  /// Something that's gone gets a window that says so.
  public static func window(for url: URL, reader: FolderReader) -> OpenFolders.Window {
    reader.facts(at: url)?.window ?? OpenFolders.Window(folder: url, state: WindowState())
  }
}
