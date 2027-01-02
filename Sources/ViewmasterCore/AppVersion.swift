import Foundation

/// A release version, `major.minor.patch` as `VERSION` holds it, compared part by part as numbers.
public struct AppVersion: Comparable, CustomStringConvertible, Hashable, Sendable {

  // MARK: Lifecycle

  public init(major: Int, minor: Int, patch: Int) {
    self.major = major
    self.minor = minor
    self.patch = patch
  }

  /// Three non-negative whole numbers separated by dots, surrounding whitespace ignored; anything
  /// else is `nil`.
  public init?(_ text: String) {
    let parts = text.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: ".", omittingEmptySubsequences: false)
    let numbers = parts.compactMap { part in
      part.allSatisfy(\.isASCII) && part.allSatisfy(\.isNumber) ? Int(part) : nil
    }

    guard parts.count == 3, numbers.count == 3 else {
      return nil
    }

    self.init(major: numbers[0], minor: numbers[1], patch: numbers[2])
  }

  // MARK: Public

  public let major: Int
  public let minor: Int
  public let patch: Int

  public var description: String {
    "\(major).\(minor).\(patch)"
  }

  /// What the release is called. Anything before 1.0.0 is a beta, said here and never in the number:
  /// "0.5.0 beta" (#170).
  public var releaseName: String {
    major == 0 ? "\(description) beta" : description
  }

  public static func <(lhs: AppVersion, rhs: AppVersion) -> Bool {
    (lhs.major, lhs.minor, lhs.patch) < (rhs.major, rhs.minor, rhs.patch)
  }

  /// Refuses a release that isn't newer than the last one published: Sparkle offers an update
  /// only when the feed's version is newer, so an equal or older one reaches nobody (research R11).
  /// `published` is nil before the first release.
  public func checkIsNewer(than published: AppVersion?) throws(ReleaseProblem) {
    if let published, self <= published {
      throw .versionNotRising(new: self, published: published)
    }
  }

}
