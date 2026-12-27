import Foundation

/// Where Ken was in a file: how far its page was scrolled, so a relaunch can go back there (FR-011).
public struct PagePlace: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(file: URL, offset: PageOffset) {
    self.file = file
    self.offset = offset
  }

  /// A place stored before pages scrolled across is at the left edge.
  public init(from decoder: any Decoder) throws {
    let stored = try decoder.container(keyedBy: CodingKeys.self)

    file = try stored.decode(URL.self, forKey: .file)

    offset = PageOffset(
      down: try stored.decode(Double.self, forKey: .offset),
      across: try stored.decodeIfPresent(Double.self, forKey: .across) ?? 0,
    )
  }

  // MARK: Public

  /// The file that was showing.
  public let file: URL

  public let offset: PageOffset

  /// The offset to restore when `file` is this place's file; otherwise nil.
  public func offset(for file: URL?) -> PageOffset? {
    if file == self.file {
      offset
    } else {
      nil
    }
  }

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(file, forKey: .file)
    try container.encode(offset.down, forKey: .offset)
    try container.encode(offset.across, forKey: .across)
  }

  // MARK: Private

  private enum CodingKeys: CodingKey {
    case file
    case offset
    case across
  }

}
