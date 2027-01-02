/// A point on a page of a PDF. Unlike how far it's scrolled, that's the same place at any size (spec 012,
/// FR-007).
public struct PDFPlace: Equatable, Sendable {

  // MARK: Lifecycle

  /// A point outside the page is at its edge, and so is one that isn't finite, which couldn't be stored.
  public init(page: Int, down: Double = 0, across: Double = 0) {
    self.page = max(0, page)
    offset = PageOffset(down: down, across: across)
  }

  // MARK: Public

  /// Counted from 0.
  public let page: Int

  /// From the page's top left corner, in the PDF's own points.
  public let offset: PageOffset

  /// The place in a PDF of this many pages: past its end, the top of its last page.
  public func within(pageCount: Int) -> PDFPlace {
    page < pageCount ? self : PDFPlace(page: pageCount - 1)
  }

}
