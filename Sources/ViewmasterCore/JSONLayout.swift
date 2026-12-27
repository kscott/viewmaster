import Foundation

/// Spreads JSON squeezed onto one line over many, indented, for display only (spec 007, FR-006).
struct JSONLayout {

  // MARK: Lifecycle

  private init(_ line: String) {
    bytes = Array(line.utf8)
    output.reserveCapacity(bytes.count * 2)
  }

  // MARK: Internal

  /// `text` itself when it's on several lines already, or isn't valid JSON. Every character but the
  /// spaces between values is kept as it was: reading the values and writing them back could reorder
  /// them and change numbers.
  static func spreadOut(_ text: String) -> String {
    let line = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard
      line.first == "{" || line.first == "[",
      !line.utf8.contains(UInt8(ascii: "\n")),
      (try? JSONSerialization.jsonObject(with: Data(line.utf8))) != nil
    else {
      return text
    }

    var layout = JSONLayout(line)
    layout.spread()
    return String(decoding: layout.output, as: UTF8.self)
  }

  // MARK: Private

  private static let spaces = Set(" \t\r".utf8)
  private static let opening = Set("{[".utf8)
  private static let closing = Set("}]".utf8)

  private let bytes: [UInt8]
  private var output = [UInt8]()
  private var index = 0
  private var depth = 0

  private mutating func spread() {
    while index < bytes.count {
      let byte = bytes[index]
      index += 1

      if byte == UInt8(ascii: "\"") {
        copyString()
      } else if Self.opening.contains(byte) {
        open(with: byte)
      } else if Self.closing.contains(byte) {
        depth -= 1
        startLine()
        output.append(byte)
      } else if byte == UInt8(ascii: ",") {
        output.append(byte)
        startLine()
      } else if byte == UInt8(ascii: ":") {
        output.append(contentsOf: ": ".utf8)
      } else if !Self.spaces.contains(byte) {
        output.append(byte)
      }
    }
  }

  private mutating func startLine() {
    output.append(UInt8(ascii: "\n"))
    output.append(contentsOf: repeatElement(UInt8(ascii: " "), count: depth * 2))
  }

  /// An empty object or list stays on its line.
  private mutating func open(with byte: UInt8) {
    output.append(byte)

    while Self.spaces.contains(bytes[index]) {
      index += 1
    }

    if Self.closing.contains(bytes[index]) {
      output.append(bytes[index])
      index += 1
    } else {
      depth += 1
      startLine()
    }
  }

  /// The string whose quotation mark was just read, as it is, to its closing one.
  private mutating func copyString() {
    let start = index - 1

    while bytes[index] != UInt8(ascii: "\"") {
      index += bytes[index] == UInt8(ascii: "\\") ? 2 : 1
    }

    index += 1
    output.append(contentsOf: bytes[start..<index])
  }

}
