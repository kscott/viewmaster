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
  public init(
    handedIn: [OpenFolders.Window],
    previouslyOpen: OpenFolders,
    defaultFolder: URL?,
    defaultFolderExists: Bool,
  ) {
    if !handedIn.isEmpty {
      self = .open(Self.windows(for: handedIn, previouslyOpen: previouslyOpen))
    } else if !previouslyOpen.windows.isEmpty {
      self = .open(previouslyOpen.windows)
    } else if let defaultFolder {
      self = defaultFolderExists ? .open([previouslyOpen.window(for: defaultFolder)]) : .reportMissingDefault(defaultFolder)
    } else {
      self = .askForFolder
    }
  }

  // MARK: Private

  /// Each as its folder's window was last time, showing the file handed in; files from one folder share
  /// a window, which shows the last of them.
  private static func windows(
    for handedIn: [OpenFolders.Window],
    previouslyOpen: OpenFolders,
  ) -> [OpenFolders.Window] {
    handedIn.reduce(into: []) { windows, asked in
      switch OpenRequest(asked, openFolders: windows.map(\.folder)) {
      case .show(let item, let index):
        windows[index].state.selection = item

      case .newWindow(let new):
        var window = previouslyOpen.window(for: new.folder)
        window.state.selection = new.state.selection ?? window.state.selection
        windows.append(window)
      }
    }
  }
}
