import Foundation

/// The last thing he did in a page, and whether a move the page makes is his doing (spec 011, FR-006).
public struct PageAction: Equatable, Sendable {

  // MARK: Lifecycle

  /// `link` is the one he opened a menu on, whose Open Link can come much later; `place` is where the page was.
  public init(at time: Date, menuOn link: URL? = nil, from place: PageOffset? = nil) {
    self.time = time
    self.link = link
    self.place = place
  }

  // MARK: Public

  /// Where the page was when he did it; nil when that was in a frame.
  public let place: PageOffset?

  public func led(to address: URL, at now: Date) -> Bool {
    address == link || now.timeIntervalSince(time) < Self.leadsFor
  }

  // MARK: Internal

  /// Long enough for a page's script to answer a click; too short for it to wait for one and go somewhere
  /// later, when he's reading.
  static let leadsFor: TimeInterval = 1

  // MARK: Private

  private let time: Date
  private let link: URL?

}
