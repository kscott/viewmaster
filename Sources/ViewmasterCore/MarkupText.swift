import Foundation

/// Reads an HTML file's text in the encoding it's written in, as browsers do: UTF-8, the one the file names,
/// or Windows Latin 1 (spec 011, FR-011).
enum MarkupText {

  // MARK: Internal

  static func text(from data: Data) -> String {
    let marks: [[UInt8]] = [[0xFE, 0xFF], [0xFF, 0xFE]]
    if marks.contains(where: data.starts(with:)), let text = String(data: data, encoding: .utf16) {
      return text
    }

    return String(data: data, encoding: .utf8)
      ?? namedEncoding(in: data).flatMap { String(data: data, encoding: $0) }
      ?? String(data: data, encoding: .windowsCP1252)
      ?? String(String.UnicodeScalarView(data.map(Unicode.Scalar.init)))
  }

  // MARK: Private

  /// How much of a file a browser looks through for the name of its encoding.
  private static let bytesThatName = 1024

  /// `<meta charset="…">`, the older `content="…; charset=…"`, or XML's `encoding="…"`.
  private static func namedEncoding(in data: Data) -> String.Encoding? {
    let start = String(decoding: data.prefix(bytesThatName), as: Unicode.ASCII.self)
    guard let name = start.firstMatch(of: /(?i)(?:charset|encoding)\s*=\s*["']?\s*([a-z0-9_:\-]+)/)?.output.1 else {
      return nil
    }

    let encoding = CFStringConvertIANACharSetNameToEncoding(String(name) as CFString)
    guard encoding != kCFStringEncodingInvalidId else {
      return nil
    }

    // Browsers read a page that says Latin 1 as Windows', which has curly quotes as well.
    let named = String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(encoding))
    return named == .isoLatin1 ? .windowsCP1252 : named
  }

}
