import Foundation

/// Reads the rows and cells of a CSV or TSV (spec 007, FR-007).
struct DelimitedText {

  // MARK: Lifecycle

  private init(_ text: String, delimiter: FileKind.Delimiter) {
    bytes = Array(text.utf8)
    self.delimiter = delimiter == .comma ? UInt8(ascii: ",") : UInt8(ascii: "\t")

    // A byte order mark isn't part of the first cell.
    if bytes.starts(with: [0xEF, 0xBB, 0xBF]) {
      index = 3
    }
  }

  // MARK: Internal

  /// Every row as long as the longest, short ones filled out with empty cells.
  static func rows(in text: String, delimiter: FileKind.Delimiter) -> [[String]] {
    var reader = DelimitedText(text, delimiter: delimiter)
    let rows = reader.readRows()
    let width = rows.lazy.map(\.count).max() ?? 0
    return rows.map { $0 + repeatElement("", count: width - $0.count) }
  }

  // MARK: Private

  private static let quote = UInt8(ascii: "\"")
  private static let lineFeed = UInt8(ascii: "\n")
  private static let carriageReturn = UInt8(ascii: "\r")

  private let bytes: [UInt8]
  private let delimiter: UInt8
  private var index = 0

  private mutating func readRows() -> [[String]] {
    var rows = [[String]]()
    while index < bytes.count {
      rows.append(readRow())
    }

    return rows
  }

  /// Up to the end of the line, and past it. Windows ends a line with both characters.
  private mutating func readRow() -> [String] {
    var row = [readCell()]
    while index < bytes.count, bytes[index] == delimiter {
      index += 1
      row.append(readCell())
    }

    if index < bytes.count, bytes[index] == Self.carriageReturn {
      index += 1
    }

    if index < bytes.count, bytes[index] == Self.lineFeed {
      index += 1
    }

    return row
  }

  /// Quotation marks count only at a cell's start; what follows the closing one is kept as it is.
  private mutating func readCell() -> String {
    var cell = [UInt8]()
    if index < bytes.count, bytes[index] == Self.quote {
      index += 1
      cell = readQuoted()
    }

    while index < bytes.count, ![delimiter, Self.lineFeed, Self.carriageReturn].contains(bytes[index]) {
      cell.append(bytes[index])
      index += 1
    }

    return String(decoding: cell, as: UTF8.self)
  }

  /// Up to the closing quotation mark, or the end of the file without one. Two in a row are one.
  private mutating func readQuoted() -> [UInt8] {
    var text = [UInt8]()
    while index < bytes.count {
      let byte = bytes[index]
      index += 1

      if byte == Self.quote {
        guard index < bytes.count, bytes[index] == Self.quote else {
          return text
        }

        index += 1
      }

      text.append(byte)
    }

    return text
  }

}
