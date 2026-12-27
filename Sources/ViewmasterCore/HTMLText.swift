import Foundation

/// Makes text safe inside HTML, in the body or in a double-quoted attribute, so a file's own markup
/// shows as characters (spec 007, FR-010).
enum HTMLText {

  // MARK: Internal

  /// Byte by byte: a file can be a hundred megabytes.
  static func escaped(_ text: String) -> String {
    var bytes = [UInt8]()
    bytes.reserveCapacity(text.utf8.count)

    for byte in text.utf8 {
      if let entity = entities[byte] {
        bytes.append(contentsOf: entity.utf8)
      } else {
        bytes.append(byte)
      }
    }

    return String(decoding: bytes, as: UTF8.self)
  }

  // MARK: Private

  private static let entities: [UInt8: String] = [
    UInt8(ascii: "&"): "&amp;",
    UInt8(ascii: "\""): "&quot;",
    UInt8(ascii: "<"): "&lt;",
    UInt8(ascii: ">"): "&gt;",
  ]

}
