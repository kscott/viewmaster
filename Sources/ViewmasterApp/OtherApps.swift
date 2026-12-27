import AppKit

/// Hands links and files to the rest of the Mac. Tests put their own in its place, so they never open
/// anything.
@MainActor
struct OtherApps {
  /// Opens a link or a file in its own app; false when there's no app for it.
  var open: (URL) -> Bool = { url in
    NSWorkspace.shared.urlForApplication(toOpen: url) != nil && NSWorkspace.shared.open(url)
  }

  /// Shows a file in Finder, selected.
  var showInFinder: (URL) -> Void = { NSWorkspace.shared.activateFileViewerSelecting([$0]) }
}
