import Foundation

/// Rows as a table styled like a note's, the first row its header (spec 007, FR-007).
enum TableFragment {

  // MARK: Internal

  static func html(from rows: [[String]]) -> String {
    let header = rows.prefix(1).map { row($0, tag: "th") }.joined()
    let body = rows.dropFirst().map { row($0, tag: "td") }.joined()
    return "<table class=\"viewmaster-table\"><thead>\(header)</thead><tbody>\(body)</tbody></table>"
  }

  // MARK: Private

  private static func row(_ cells: [String], tag: String) -> String {
    let cells = cells.map { "<\(tag)>\(text($0))</\(tag)>" }
    return "<tr>\(cells.joined())</tr>"
  }

  private static func text(_ cell: String) -> String {
    HTMLText.escaped(cell).split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).joined(separator: "<br>")
  }

}
