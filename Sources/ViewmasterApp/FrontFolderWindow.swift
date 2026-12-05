import Observation

/// The folder window in front, observable, so View menu commands follow the window they act on.
@MainActor
@Observable
final class FrontFolderWindow {
  /// Nil when no folder window is open.
  var model: FolderWindowModel?

  /// Whether the front window shows its sidebar; nil when there's no folder window.
  var isSidebarVisible: Bool? {
    model?.state.isSidebarVisible
  }
}
