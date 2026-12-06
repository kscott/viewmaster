import Foundation

/// Whether the app starts its updater: only when its bundle names an https feed and carries the
/// key updates are signed with. A `swift run` build has neither, and stays quiet. Sparkle reads
/// both from the bundle itself; this only decides whether to start it.
public enum UpdaterSetup: Equatable, Sendable {
  case start
  case off

  // MARK: Lifecycle

  /// `info` is the app's Info.plist, as the bundle reads it.
  public init(info: [String: Any]) {
    guard
      let feedText = info["SUFeedURL"] as? String,
      URL(string: feedText)?.scheme == "https",
      let key = info["SUPublicEDKey"] as? String,
      !key.isEmpty
    else {
      self = .off
      return
    }

    self = .start
  }
}
