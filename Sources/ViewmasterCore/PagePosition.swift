/// Where he is in the page showing.
public enum PagePosition: Equatable, Sendable {
  /// A web page scrolled this far.
  case scrolled(PageOffset)

  case inPDF(PDFPlace)

  // MARK: Public

  /// A page's top, where it opens.
  public static let start = PagePosition.scrolled(.start)
}
