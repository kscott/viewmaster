import Foundation

/// Decides what the app opens at launch: folders handed in, last time's windows, or the default folder (FR-004a).
public enum LaunchPlan: Equatable, Sendable {
  /// Open these windows, in this order.
  case open([OpenFolders.Window])

  /// The default folder is set but gone: say so, naming it, then open Settings.
  case reportMissingDefault(URL)

  /// No default folder: show the Open dialog; cancelling it leaves the empty window.
  case askForFolder

  // MARK: Lifecycle

  /// `handedIn` came from Finder, the Dock or the command line before launch finished;
  /// `previouslyOpen` are the windows open at the last quit (research R8). Each of those comes back as
  /// it was, two on one folder included.
  public init(handedIn: [URL], previouslyOpen: OpenFolders, defaultFolder: URL?, defaultFolderExists: Bool) {
    if !handedIn.isEmpty {
      self = .open(handedIn.map(previouslyOpen.window(for:)))
    } else if !previouslyOpen.windows.isEmpty {
      self = .open(previouslyOpen.windows)
    } else if let defaultFolder {
      self = defaultFolderExists ? .open([previouslyOpen.window(for: defaultFolder)]) : .reportMissingDefault(defaultFolder)
    } else {
      self = .askForFolder
    }
  }
}
