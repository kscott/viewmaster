/// What draws a page, which each is set up, loaded and zoomed in its own way.
public enum PageDrawing: Equatable, Sendable {
  /// The web view, from a document Viewmaster wrote.
  case built

  /// A web view of its own, from an HTML file at its own address (spec 011).
  case webFile

  /// The Mac's PDF viewer (spec 012).
  case pdf
}
