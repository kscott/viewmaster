/// How a picture file holds its picture, which says how its page is made and what its full size is
/// (spec 008).
public enum PictureFormat: Equatable, Hashable, Sendable {
  /// Text that describes a drawing: it has a source to show, and no size in pixels.
  case svg

  /// Pixels: a photo, a screenshot, an icon.
  case bitmap
}
