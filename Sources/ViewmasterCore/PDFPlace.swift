/// A point on a page of a PDF. Unlike how far it's scrolled, that's the same place at any size (spec 012,
/// FR-007).
public struct PDFPlace: Equatable, Sendable {

  // MARK: Lifecycle

  /// A point outside the page is at its edge, and so is one that isn't finite, which couldn't be stored.
  public init(page: Int, down: Double = 0, across: Double = 0) {
    self.page = max(0, page)
    offset = PageOffset(down: down, across: across)
  }

  /// From the end of a link, as browsers have it: `page=12`, or `page=12&view=FitH,500` for 500 points down that
  /// page. Nil when it names no page.
  public init?(fragment: String) {
    let parts = fragment.split(separator: "&").map { $0.split(separator: "=", maxSplits: 1).map(String.init) }
    let values = Dictionary(parts.filter { $0.count == 2 }.map { ($0[0], $0[1]) }) { first, _ in first }

    guard let number = values["page"].flatMap({ Int($0) }), number > 0 else {
      return nil
    }

    let view = values["view"]?.split(separator: ",") ?? []
    self.init(page: number - 1, down: view.first == "FitH" ? view.last.flatMap { Double($0) } ?? 0 : 0)
  }

  // MARK: Public

  /// Counted from 0.
  public let page: Int

  /// From the page's top left corner, in the PDF's own points.
  public let offset: PageOffset

  /// The place as the end of a link. How far across isn't in it.
  public var fragment: String {
    offset.down > 0 ? "page=\(page + 1)&view=FitH,\(offset.down)" : "page=\(page + 1)"
  }

  /// The place in a PDF of this many pages: past its end, the top of its last page.
  public func within(pageCount: Int) -> PDFPlace {
    page < pageCount ? self : PDFPlace(page: pageCount - 1)
  }

}
