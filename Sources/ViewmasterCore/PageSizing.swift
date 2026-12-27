/// What the View menu's size items change on a page.
public enum PageSizing: Equatable, Sendable {
  /// The size of its text; images in it stay as they are.
  case text

  /// How large the picture is drawn.
  case picture(PictureFormat)
}
