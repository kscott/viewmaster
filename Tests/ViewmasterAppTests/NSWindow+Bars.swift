import AppKit

/// The bars at the bottom of a folder window, as he sees them.
extension NSWindow {

  // MARK: Internal

  /// The names of the bars that can be seen, as the View menu has them.
  var barsInSight: [String] {
    bars.filter { isInSight($0.view) }.map(\.name)
  }

  /// What the status bar says, the find bar in it included; nothing while it's hidden.
  var statusBarTexts: [String] {
    bars.filter { $0.name == "Status Bar" && isInSight($0.view) }.flatMap { spokenTexts(in: $0.view) }
  }

  // MARK: Private

  private var bars: [(name: String, view: NSView)] {
    let pane = (contentViewController as? NSSplitViewController)?.splitViewItems.last
    let accessories = pane?.bottomAlignedAccessoryViewControllers ?? []
    return zip(["Status Bar", "Path Bar"], accessories).map { ($0, $1.view) }
  }

  private func isInSight(_ view: NSView) -> Bool {
    view.window === self && !view.isHiddenOrHasHiddenAncestor && view.visibleRect.height > 10
  }

}
