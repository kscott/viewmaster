import PDFKit
import ViewmasterCore

/// Where things are in the viewer, by page and point, which stay true at any size. A page may be turned, so
/// it's always measured as it's drawn.
extension PDFView {

  // MARK: Internal

  /// The part the title bar and the bottom bars leave clear.
  var clearArea: NSRect {
    let covered = safeAreaInsets

    return NSRect(
      x: bounds.minX + covered.left,
      y: bounds.minY + covered.bottom,
      width: max(0, bounds.width - covered.left - covered.right),
      height: max(0, bounds.height - covered.top - covered.bottom),
    )
  }

  /// The top left corner of what can be seen: where a page's place is measured.
  var clearCorner: NSPoint {
    NSPoint(x: clearArea.minX, y: clearArea.maxY)
  }

  /// The pages that can be seen, in order. PDFKit's own list is a moment behind after a scroll.
  var pagesInSight: [PDFPage] {
    guard
      let document,
      let first = page(for: NSPoint(x: bounds.midX, y: bounds.maxY), nearest: true).map(document.index(for:)),
      let last = page(for: NSPoint(x: bounds.midX, y: bounds.minY), nearest: true).map(document.index(for:)),
      first <= last
    else {
      return []
    }

    return (first...last).compactMap(document.page(at:))
  }

  /// The place drawn at a point of the view; nil without a document. The gap between two pages is the top of
  /// the second.
  func place(at point: NSPoint) -> PDFPlace? {
    guard let document, let page = page(for: point, nearest: true) else {
      return nil
    }

    let frame = frame(of: page)
    let next = document.index(for: page) + 1

    if point.y < frame.minY, next < document.pageCount {
      return PDFPlace(page: next)
    }

    return PDFPlace(
      page: document.index(for: page),
      down: (frame.maxY - point.y) / scaleFactor,
      across: (point.x - frame.minX) / scaleFactor,
    )
  }

  /// The place a link in the PDF leads to. One that names a page but no point leads to its top.
  func place(of destination: PDFDestination) -> PDFPlace? {
    guard let document, let page = destination.page else {
      return nil
    }

    let index = document.index(for: page)
    guard index != NSNotFound else {
      return nil
    }

    let unspecified = CGFloat(kPDFDestinationUnspecifiedValue)
    guard destination.point.y < unspecified else {
      return PDFPlace(page: index)
    }

    let edge = page.bounds(for: displayBox)
    let point = NSPoint(x: destination.point.x < unspecified ? destination.point.x : edge.minX, y: destination.point.y)
    return PDFPlace(page: index, down: (frame(of: page).maxY - convert(point, from: page).y) / scaleFactor)
  }

  /// Scrolls until `place` is at `target`, as near as the ends of the PDF let it.
  func scroll(_ place: PDFPlace, to target: NSPoint) {
    guard let document, let page = document.page(at: place.within(pageCount: document.pageCount).page) else {
      return
    }

    // PDFKit is a moment behind after a scroll, and a change of size then would bring back the page it was on (#159).
    if currentPage != page {
      go(to: page)
    }

    let offset = place.within(pageCount: document.pageCount).offset
    let frame = frame(of: page)
    scroll(NSPoint(x: frame.minX + offset.across * scaleFactor, y: frame.maxY - offset.down * scaleFactor), to: target)
  }

  /// Scrolls until what's drawn at `point` is at `target`.
  func scroll(_ point: NSPoint, to target: NSPoint) {
    guard let documentView, let scrollView = documentView.enclosingScrollView else {
      return
    }

    let from = documentView.convert(point, from: self)
    let to = documentView.convert(target, from: self)
    let clip = scrollView.contentView
    let next = clip.constrainBoundsRect(clip.bounds.offsetBy(dx: from.x - to.x, dy: from.y - to.y))
    clip.scroll(to: next.origin)
    scrollView.reflectScrolledClipView(clip)
  }

  // MARK: Private

  private func frame(of page: PDFPage) -> NSRect {
    convert(page.bounds(for: displayBox), from: page)
  }

}
