import Foundation

/// Where Ken was in a file: how far down its page was scrolled, so a relaunch can go back there
/// (FR-011).
public struct PagePlace: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  /// A negative `offset`, from a page pulled past its top, is the top. So is one that isn't
  /// finite: it couldn't be stored, and would take every remembered window with it.
  public init(file: URL, offset: Double) {
    self.file = file
    self.offset = offset.isFinite ? max(0, offset) : 0
  }

  // MARK: Public

  /// The file that was showing.
  public let file: URL

  /// Points scrolled from the top of its page.
  public let offset: Double

  /// The offset to restore when `file` is this place's file; otherwise nil.
  public func offset(for file: URL?) -> Double? {
    if file == self.file {
      offset
    } else {
      nil
    }
  }

}
