import Foundation

// MARK: - PaneContent

/// What the main pane shows. Everything that isn't a page names its item (constitution V).
public enum PaneContent: Equatable, Sendable {
  /// A file Viewmaster shows, or a folder's README or index.
  case page(RenderedPage)

  /// A folder with no README or index (FR-016).
  case folderPlaceholder(name: String, folderCount: Int, fileCount: Int)

  /// A file Viewmaster doesn't preview yet (FR-017).
  case noPreview(name: String)

  /// A PDF that takes a password, and whether the last one given didn't open it. Never holds the password.
  case locked(name: String, wasWrong: Bool)

  /// Something that couldn't be shown, and why.
  case problem(PaneProblem)

  /// The empty window: no folder open.
  case noFolderOpen

  /// The selection's folder hasn't been read yet, as with a window restored at launch: show
  /// nothing until it is, rather than calling the item gone.
  case notReadYet

  // MARK: Public

  /// Whether there's a page to act on, as Find does; the other cases are Viewmaster's own words.
  public var showsPage: Bool {
    switch self {
    case .page: true
    case .folderPlaceholder,
         .noPreview,
         .locked,
         .problem,
         .noFolderOpen,
         .notReadYet: false
    }
  }

  /// Whether it says how many items a folder has, which changes with the items the sidebar lists.
  public var countsItems: Bool {
    switch self {
    case .folderPlaceholder: true
    case .page,
         .noPreview,
         .locked,
         .problem,
         .noFolderOpen,
         .notReadYet: false
    }
  }

  /// What a placeholder folder holds, in words: "2 folders, 1 file".
  public static func contentsSummary(folderCount: Int, fileCount: Int) -> String {
    "\(counted(folderCount, "folder")), \(counted(fileCount, "file"))"
  }

  // MARK: Private

  private static func counted(_ number: Int, _ noun: String) -> String {
    number == 1 ? "1 \(noun)" : "\(number) \(noun)s"
  }
}

// MARK: - PaneProblem

/// Something the pane couldn't show, with the words the window uses to say so.
public struct PaneProblem: Error, Equatable, Sendable {

  // MARK: Lifecycle

  public init(itemName: String, kind: Kind) {
    self.itemName = itemName
    self.kind = kind
  }

  /// Why reading failed; `missingKind` says what it means for the item to be gone.
  init(_ error: FolderReadError, missingKind: Kind) {
    let kind = error.cause == .missing ? missingKind : .unreadable(reason: error.reason)
    self.init(itemName: error.itemName, kind: kind)
  }

  // MARK: Public

  public enum Kind: Equatable, Sendable {
    case unreadable(reason: String)
    case missing
    case folderMissing
    case empty
    case tooBig
    case themeMissing

    /// WebKit's process for the page died, as it can on a huge one.
    case pageStopped

    /// Git's own, which Viewmaster never shows.
    case gitFile
  }

  public let itemName: String
  public let kind: Kind

  /// The pane's heading, naming the item: "“Projects” was removed" (Ken, 2026-12-02).
  public var headline: String {
    switch kind {
    case .unreadable: "Can’t read “\(itemName)”"
    case .missing: "“\(itemName)” was removed"
    case .folderMissing: "The folder “\(itemName)” was removed"
    case .empty: "“\(itemName)” is empty"
    case .tooBig: "“\(itemName)” is too big to show"
    case .themeMissing: "Viewmaster’s theme file “\(itemName)” is missing"
    case .pageStopped: "The page for “\(itemName)” stopped working"
    case .gitFile: GitFiles.explanation
    }
  }

  /// A line under the heading, only when there's more to say than the heading does.
  public var detail: String? {
    switch kind {
    case .unreadable(let reason): reason
    case .themeMissing: "Reinstall the app."
    case .pageStopped: "Go to another file and back to try again."
    case .missing,
         .folderMissing,
         .empty,
         .tooBig,
         .gitFile: nil
    }
  }

}
