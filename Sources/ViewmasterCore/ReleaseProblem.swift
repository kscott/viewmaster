/// Why a release can't go ahead, in the words `viewmaster-release` prints.
public enum ReleaseProblem: Error, Equatable, Sendable {
  case notesMissing(path: String)
  case notesEmpty(AppVersion)
  case versionNotRising(new: AppVersion, published: AppVersion)
  case badVersion(String)
  case badArgument(name: String, reason: String)

  /// The published feed, read back, didn't list the release; carries `FeedCheck`'s message.
  case feedCheckFailed(String)

  // MARK: Public

  public var message: String {
    switch self {
    case .notesMissing(let path):
      "No approved release notes: \(path) doesn't exist."
    case .notesEmpty(let version):
      "The release notes for \(version) are empty."
    case .versionNotRising(let new, let published):
      "VERSION is \(new), but \(published) is already published. Raise VERSION."
    case .badVersion(let text):
      "“\(text)” isn't a version (major.minor.patch)."
    case .badArgument(let name, let reason):
      "\(name) \(reason)."
    case .feedCheckFailed(let message):
      message
    }
  }
}
