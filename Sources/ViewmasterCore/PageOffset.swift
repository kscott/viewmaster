/// How far a page is scrolled, in points: down it, and across one that's wider than the window.
public struct PageOffset: Equatable, Sendable {

  // MARK: Lifecycle

  /// A negative distance, from a page pulled past its edge, is the edge. So is one that isn't finite: it
  /// couldn't be stored, and would take every remembered window with it.
  public init(down: Double, across: Double = 0) {
    self.down = Self.distance(down)
    self.across = Self.distance(across)
  }

  // MARK: Public

  /// The page's top left corner.
  public static let start = PageOffset(down: 0)

  public let down: Double
  public let across: Double

  // MARK: Private

  private static func distance(_ reported: Double) -> Double {
    reported.isFinite ? max(0, reported) : 0
  }

}
