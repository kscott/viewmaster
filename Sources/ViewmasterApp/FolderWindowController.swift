import AppKit
import SwiftUI
import ViewmasterCore

/// One folder window: an `NSWindow` hosting `FolderWindow`, titled with its folder (research R8).
@MainActor
final class FolderWindowController: NSWindowController, NSWindowDelegate {

  // MARK: Lifecycle

  init(model: FolderWindowModel, onClose: @escaping (FolderWindowController) -> Void) {
    self.model = model
    self.onClose = onClose

    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 1000, height: 700),
      styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
      backing: .buffered,
      defer: false,
    )

    let hosting = NSHostingController(rootView: FolderWindow(model: model))
    hosting.sceneBridgingOptions = [.toolbars]
    window.contentViewController = hosting
    window.center()
    super.init(window: window)
    window.delegate = self
    showFolder()
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  let model: FolderWindowModel

  var isEmpty: Bool {
    model.folder == nil
  }

  /// Shows `folder` in this window: used to fill the empty window.
  func open(_ folder: URL) {
    model.open(folder)
    showFolder()
  }

  func windowWillClose(_: Notification) {
    onClose(self)
  }

  // MARK: Private

  private let onClose: (FolderWindowController) -> Void

  private func showFolder() {
    guard let window else { return }
    window.title = model.title
    window.representedURL = model.folder

    if let folder = model.folder {
      window.setFrameAutosaveName("Viewmaster \(folder.path)")
    }
  }

}
