import Foundation

/// One release as the update feed lists it: its version, where to download it, how big it is,
/// its update signature and its notes.
public struct AppcastItem: Equatable, Sendable {

  // MARK: Lifecycle

  /// `publishedAt` is passed in, never read from the clock, so the feed is reproducible.
  public init(
    version: AppVersion,
    downloadURL: URL,
    length: Int,
    signature: String,
    notes: ReleaseNotes,
    publishedAt: Date,
  ) throws(ReleaseProblem) {
    guard length > 0 else {
      throw .badArgument(name: "length", reason: "must be more than 0")
    }

    guard !signature.isEmpty else {
      throw .badArgument(name: "signature", reason: "is empty")
    }

    guard downloadURL.scheme == "https" else {
      throw .badArgument(name: "url", reason: "must be https")
    }

    self.version = version
    self.downloadURL = downloadURL
    self.length = length
    self.signature = signature
    self.notes = notes
    self.publishedAt = publishedAt
  }

  // MARK: Public

  public let version: AppVersion
  public let downloadURL: URL
  public let length: Int
  public let signature: String
  public let notes: ReleaseNotes
  public let publishedAt: Date

  /// The oldest macOS the app runs on, matching `LSMinimumSystemVersion` in its Info.plist.
  public var minimumSystemVersion: String {
    "26.0"
  }

}
