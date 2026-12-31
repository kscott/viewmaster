import Foundation
import UniformTypeIdentifiers

/// What the disk says about one path, as far as following a link to it goes (spec 006).
public struct FileFacts: Equatable, Sendable {

  // MARK: Lifecycle

  /// `target` is what `item` leads to in the end, symlinks and Finder aliases followed. `type` and
  /// `isPackage` are the target's. `holdsText` is false for a file whose name doesn't say what it is,
  /// and whose contents aren't text. `gitFolder` is the nearest one holding it, if any.
  init(item: FolderItem, target: URL, type: UTType?, isPackage: Bool?, holdsText: Bool, gitFolder: URL?) {
    url = item.url
    self.gitFolder = gitFolder

    // Viewmaster shows a script as text and never runs it, so what it could do doesn't matter.
    if item.isGitFile || GitFiles.contains(target) {
      kind = .gitFile
    } else if case .file(let fileKind) = item.kind, fileKind.isShown, holdsText {
      kind = .shown
    } else if Self.wouldRun(type, fileExtension: target.pathExtension) {
      kind = .runnable
    } else if item.isFolder, isPackage != true {
      kind = .folder
    } else {
      kind = .other
    }
  }

  // MARK: Public

  public enum Kind: Equatable, Sendable {
    case folder

    /// A file Viewmaster shows, a script included.
    case shown

    /// An app or a program: opening it would run it.
    case runnable

    /// Any other file, or a document that's a folder on disk, such as an `.rtfd`.
    case other

    /// `.git`, or a file or folder inside it: never shown, or handed to another app.
    case gitFile
  }

  /// Spelled as the folders holding it list it, whatever the link's capitals.
  public let url: URL

  public let kind: Kind

  /// The window that shows it: a folder's own, or for a file the one on its git project, with the file
  /// selected. A file in no git project gets the folder right around it (Ken, 2026-12-26, #113). Git's own
  /// files and folders get their project's, whose page says they aren't shown.
  public var window: OpenFolders.Window {
    if kind == .folder {
      OpenFolders.Window(folder: url, state: WindowState())
    } else {
      OpenFolders.Window(folder: gitFolder ?? url.deletingLastPathComponent(), state: WindowState(selection: url))
    }
  }

  // MARK: Private

  /// Files that can hold a command or lead to an app, though their type doesn't say so.
  private static let runnableExtensions: Set = ["terminal", "fileloc", "inetloc"]

  private let gitFolder: URL?

  /// The type decides, not the "executable" permission, which plain text files can have.
  private static func wouldRun(_ type: UTType?, fileExtension: String) -> Bool {
    runnableExtensions.contains(fileExtension.lowercased())
      || [UTType.executable, .script].contains { type?.conforms(to: $0) == true }
  }

}
