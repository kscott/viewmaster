import AppKit

extension NSWindow {
  /// Every view of one kind in the window, its toolbar and bars included.
  func views<Kind: NSView>(_: Kind.Type) -> [Kind] {
    func all(in view: NSView) -> [NSView] {
      [view] + view.subviews.flatMap(all)
    }

    return contentView?.superview.map(all)?.compactMap { $0 as? Kind } ?? []
  }
}
