import Foundation

/// Throwaway trial, never merged: any text file as a page in the notes' own look.
enum TextFileTrial {
  static func fragment(for file: URL, reader: FolderReader) -> String? {
    let ext = file.pathExtension.lowercased()
    let size = (try? file.resolvingSymlinksInPath().resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? .max
    guard !["svg", "rtf", "pdf"].contains(ext), size < 2_000_000 else { return nil }
    guard let text = try? reader.text(of: file), !text.contains("\0") else { return nil }
    if ext == "csv" || ext == "tsv" { return table(text, delimiter: ext == "csv" ? "," : "\t") }
    let language = language(ext: ext, text: text)
    return "<pre class=\"viewmaster-file\" lang=\"\(language)\"><code>\(escaped(text))</code></pre>"
  }

  private static func language(ext: String, text: String) -> String {
    if case .code(let language) = FileKind(fileName: "a." + ext) { return language }
    if ["plist", "html", "xml", "entitlements"].contains(ext) { return "xml" }
    if ext == "resolved" { return "json" }
    let first = text.prefix { !$0.isNewline }
    guard first.hasPrefix("#!") else { return "plaintext" }
    if first.contains("python") { return "python" }
    if first.contains("ruby") { return "ruby" }
    if first.contains("node") { return "javascript" }
    return "bash"
  }

  private static func escaped(_ text: String) -> String {
    text.replacing("&", with: "&amp;").replacing("<", with: "&lt;").replacing(">", with: "&gt;")
  }

  private static func table(_ text: String, delimiter: Character) -> String {
    var rows = [[String]](), row = [String](), cell = "", quoted = false
    let all = Array(text)
    var i = 0
    while i < all.count {
      let c = all[i]
      if quoted {
        if c == "\"", i + 1 < all.count, all[i + 1] == "\"" { cell.append(c); i += 1 }
        else if c == "\"" { quoted = false }
        else { cell.append(c) }
      } else if c == "\"" { quoted = true }
      else if c == delimiter { row.append(cell); cell = "" }
      else if c.isNewline { row.append(cell); rows.append(row); row = []; cell = "" }
      else { cell.append(c) }
      i += 1
    }
    if !cell.isEmpty || !row.isEmpty { row.append(cell); rows.append(row) }
    func line(_ cells: [String], _ tag: String) -> String {
      "<tr>" + cells.map { "<\(tag)>\(escaped($0))</\(tag)>" }.joined() + "</tr>"
    }
    let head = rows.first.map { line($0, "th") } ?? ""
    return "<table><thead>\(head)</thead><tbody>\(rows.dropFirst().map { line($0, "td") }.joined())</tbody></table>"
  }
}
