/// What the View menu's size items change on a page.
public enum PageSizing: Equatable, Sendable {
  /// The size of its text; images in it stay as they are.
  case text

  /// How large the picture is drawn.
  case picture(PictureFormat)

  /// All of an HTML page, pictures included, as in a browser (spec 011, FR-010).
  case page

  /// How large a PDF's pages are drawn (spec 012, FR-006).
  case pdf
}
