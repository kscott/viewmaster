import CoreGraphics

/// Decides where a folder's first window goes: tall like a reading window, wide enough for the
/// sidebar and a full text column, centered on the screen (HIG Windows: "a default Safari window
/// is tall because most webpages are much longer than they are wide"). A saved frame wins.
public enum InitialWindowFrame {

  /// The sidebar at its default width beside the ~75-character column with its margins.
  public static let preferredWidth: CGFloat = 1120

  /// The window's smallest size, which nothing goes under: the narrowest sidebar beside the narrowest
  /// pane, which fits the find bar and a link's address in the status bar.
  public static let minimumSize = CGSize(width: 750, height: 450)

  /// Space kept between the window and the screen's edges.
  public static let margin: CGFloat = 24

  /// `screen` is the visible part of the screen: below the menu bar, beside the Dock.
  public static func frame(in screen: CGRect) -> CGRect {
    let room = screen.insetBy(dx: margin, dy: margin)
    let size = CGSize(
      width: max(min(preferredWidth, room.width), minimumSize.width),
      height: max(room.height, minimumSize.height),
    )

    return CGRect(x: screen.midX - size.width / 2, y: screen.midY - size.height / 2, width: size.width, height: size.height)
  }

}
