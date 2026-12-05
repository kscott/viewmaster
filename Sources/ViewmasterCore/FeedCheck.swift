import Foundation

/// What reading the published feed back found: whether it lists the release just published
/// (FR-010), and what the release prints when it doesn't.
public enum FeedCheck: Equatable, Sendable {
  case listed

  /// A feed, but not listing that version at that URL; carries the versions it did list.
  case missing(found: [String])

  /// Not a feed at all: an HTML error page, an empty body, broken XML.
  case unreadable

  // MARK: Public

  /// What went wrong, or nil when the feed lists the release.
  public func message(version: AppVersion, downloadURL: URL) -> String? {
    switch self {
    case .listed:
      nil

    case .missing(let found):
      "The published feed doesn't list \(version) at \(downloadURL.absoluteString). "
        + "It lists: \(found.isEmpty ? "nothing" : found.joined(separator: ", "))."

    case .unreadable:
      "What the feed URL returned isn't an update feed."
    }
  }
}
