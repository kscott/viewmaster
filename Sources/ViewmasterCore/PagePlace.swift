import Foundation

/// Where Ken was in a file, so a relaunch can go back there (FR-011).
public struct PagePlace: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(file: URL, position: PagePosition) {
    self.file = file
    self.position = position
  }

  /// A place stored before pages scrolled across is at the left edge, and one without a page number isn't in
  /// a PDF.
  public init(from decoder: any Decoder) throws {
    let stored = try decoder.container(keyedBy: CodingKeys.self)
    file = try stored.decode(URL.self, forKey: .file)

    let down = try stored.decode(Double.self, forKey: .offset)
    let across = try stored.decodeIfPresent(Double.self, forKey: .across) ?? 0

    position =
      if let page = try stored.decodeIfPresent(Int.self, forKey: .page) {
        .inPDF(PDFPlace(page: page, down: down, across: across))
      } else {
        .scrolled(PageOffset(down: down, across: across))
      }
  }

  // MARK: Public

  /// The file that was showing.
  public let file: URL

  public let position: PagePosition

  /// The position to restore when `file` is this place's file; otherwise nil.
  public func position(for file: URL?) -> PagePosition? {
    if file == self.file {
      position
    } else {
      nil
    }
  }

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(file, forKey: .file)

    let offset: PageOffset
    switch position {
    case .scrolled(let scrolled):
      offset = scrolled

    case .inPDF(let place):
      offset = place.offset
      try container.encode(place.page, forKey: .page)
    }

    try container.encode(offset.down, forKey: .offset)
    try container.encode(offset.across, forKey: .across)
  }

  // MARK: Private

  private enum CodingKeys: CodingKey {
    case file
    case page
    case offset
    case across
  }

}
