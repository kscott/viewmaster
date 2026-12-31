import Foundation

/// Whether a page may go where it's going: within itself always, anywhere else only when he took it there
/// (spec 011, FR-006).
public struct PageMove: Equatable, Sendable {

  // MARK: Lifecycle

  /// `page` is the address the page was loaded from. `isInFrame` says that only a frame in it moves, and
  /// `isHis` that he did something just now that led there (`PageAction`).
  public init(to address: URL, from page: URL, isInFrame: Bool, isHis: Bool) {
    // What follows the path is the page's own business: a heading, or something for its script.
    // `about:blank` has a path or none, depending on whose URL it is.
    let isSamePath = address.scheme == page.scheme && address.path == page.path
    let isWithinPage = isSamePath || address.absoluteString == page.absoluteString

    if isInFrame {
      answer = .goAhead
    } else if isWithinPage {
      answer = isHis && address.fragment != nil ? .jump : .goAhead
    } else {
      answer = isHis ? .follow : .refuse
    }
  }

  // MARK: Public

  public enum Answer: Equatable, Sendable {
    case goAhead

    /// Go ahead, to another place in the page, which Back returns from.
    case jump

    /// Don't go there; do what a click on a link to it does.
    case follow

    case refuse
  }

  public let answer: Answer

}
