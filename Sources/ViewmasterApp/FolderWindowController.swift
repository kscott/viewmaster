import AppKit
import SwiftUI
import ViewmasterCore

/// One folder window: an `NSWindow` titled with the name of what it shows, opening in its saved
/// place or offset from the window in front.
@MainActor
final class FolderWindowController: NSWindowController, NSWindowDelegate, NSToolbarDelegate {

  // MARK: Lifecycle

  /// `inFront` is the folder window now in front, if any: a new window opens offset from it.
  init(model: FolderWindowModel, inFront: NSWindow?, onClose: @escaping (FolderWindowController) -> Void) {
    self.model = model
    self.onClose = onClose
    findBar = FindBarController(finder: model.finder)
    arrows = TrailToolbarItem(navigator: model.navigator)

    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 1000, height: 700),
      styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
      backing: .buffered,
      defer: false,
    )

    window.contentViewController = FolderSplitViewController(model: model)
    window.contentMinSize = InitialWindowFrame.minimumSize
    window.toolbarStyle = .unified

    // A folder's first window; a frame saved for the folder replaces it in `restoreFrame`.
    if let screen = NSScreen.main {
      window.setFrame(InitialWindowFrame.frame(in: screen.visibleFrame), display: false)
    }

    super.init(window: window)

    let toolbar = NSToolbar(identifier: "FolderWindow")
    toolbar.delegate = self
    toolbar.displayMode = .iconOnly
    window.toolbar = toolbar
    window.delegate = self
    connectFindBar()

    if !restoreFrame(), let inFront {
      cascade(from: inFront)
    }

    showTitle()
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

  /// Shows `window`'s folder in this one: used to fill the empty window.
  func open(_ window: OpenFolders.Window) {
    model.open(window)
    restoreFrame()
  }

  /// Shows `item`, asked for from outside this window, and brings the window forward.
  func show(_ item: URL, start: PageStart) {
    model.navigator.didAsk(for: item, start: start)
    window?.deminiaturize(nil)
    window?.makeKeyAndOrderFront(nil)
  }

  func windowWillClose(_: Notification) {
    onClose(self)
  }

  /// The standard Toggle Sidebar button at the sidebar's trailing edge, where macOS 26 puts it
  /// for a SwiftUI split view; the tracking separator keeps it there as the sidebar resizes. The
  /// arrows are before the title, and the find bar is at the page's end.
  func toolbarDefaultItemIdentifiers(_: NSToolbar) -> [NSToolbarItem.Identifier] {
    [
      .flexibleSpace,
      .toggleSidebar,
      .sidebarTrackingSeparator,
      arrows.item.itemIdentifier,
      .flexibleSpace,
      findBar.item.itemIdentifier,
    ]
  }

  func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
    toolbarDefaultItemIdentifiers(toolbar)
  }

  func toolbar(
    _: NSToolbar,
    itemForItemIdentifier identifier: NSToolbarItem.Identifier,
    willBeInsertedIntoToolbar _: Bool,
  ) -> NSToolbarItem? {
    // The rest are AppKit's own, which it makes without the delegate.
    [arrows.item, findBar.item].first { $0.itemIdentifier == identifier }
  }

  // MARK: Private

  private let onClose: (FolderWindowController) -> Void
  private let findBar: FindBarController
  private let arrows: TrailToolbarItem

  /// ⌘F shows the bar and gives it the keyboard; closing it gives the keyboard back to the page.
  private func connectFindBar() {
    let finder = model.finder
    finder.didOpen = { [weak self] in self?.findBar.focus() }

    finder.didClose = { [weak self] in
      guard let self else { return }

      if findBar.hasFocus {
        window?.makeFirstResponder(finder.script.page)
      }

      findBar.item.isHidden = true
    }
  }

  /// Gives the window the frame saved for its folder, and saves its frame there from now on.
  /// False when it has no place of its own: nothing saved, or another window already has that place.
  @discardableResult
  private func restoreFrame() -> Bool {
    guard let window, let folder = model.folder else {
      return false
    }

    let name = "Viewmaster \(folder.path)"
    let isPlaceTaken = NSApp.windows.contains { $0 !== window && $0.frameAutosaveName == name }
    let hasSavedFrame = window.setFrameUsingName(name)
    window.setFrameAutosaveName(name)
    return hasSavedFrame && !isPlaceTaken
  }

  /// Places the window by AppKit's own cascade, as Finder's are, stepping on while another window
  /// is exactly there (research R9).
  private func cascade(from inFront: NSWindow) {
    guard let window else {
      return
    }

    let others = NSApp.windows.filter { $0 !== window && $0.isVisible }
    var next = inFront.cascadeTopLeft(from: .zero)

    // One step more than there are windows to land on.
    for _ in 0...others.count {
      next = window.cascadeTopLeft(from: next)

      if !others.contains(where: { $0.frame.origin == window.frame.origin }) {
        return
      }
    }
  }

  /// Titles the window with the name of what it shows, its proxy icon that item, then waits for
  /// the next change (research R3).
  private func showTitle() {
    withObservationTracking {
      window?.title = model.title
      window?.representedURL = model.proxyItem
    } onChange: { [weak self] in
      Task { @MainActor in self?.showTitle() }
    }
  }

}
