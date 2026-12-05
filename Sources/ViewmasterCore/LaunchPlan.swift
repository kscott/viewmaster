import Foundation

/// Decides what the app opens at launch: folders handed in, last time's windows, or the default folder (FR-004a).
public enum LaunchPlan: Equatable, Sendable {
  /// Open these folders, each in its own window, in this order.
  case open([URL])

  /// The default folder is set but gone: say so, naming it, then open Settings.
  case reportMissingDefault(URL)

  /// No default folder: show the Open dialog; cancelling it leaves the empty window.
  case askForFolder

  // MARK: Lifecycle

  /// `handedIn` came from Finder, the Dock or the command line before launch finished;
  /// `previouslyOpen` are the windows open at the last quit (research R8).
  public init(handedIn: [URL], previouslyOpen: [URL], defaultFolder: URL?, defaultFolderExists: Bool) {
    if !handedIn.isEmpty {
      self = .open(handedIn)
    } else if !previouslyOpen.isEmpty {
      self = .open(previouslyOpen)
    } else if let defaultFolder {
      self = defaultFolderExists ? .open([defaultFolder]) : .reportMissingDefault(defaultFolder)
    } else {
      self = .askForFolder
    }
  }
}
