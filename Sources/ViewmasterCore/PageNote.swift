import Foundation

/// The line above a page that isn't what he'd expect, saying why (spec 007, FR-015).
enum PageNote: String {
  case noColors = "Shown without colors: coloring a file this long would take too long."
  case noTable = "Shown as plain text: this is too many cells for a table."
  case noPage = "Shown as its source: this note is too big to show as a page."

  var html: String {
    "<p class=\"viewmaster-page-note\">\(HTMLText.escaped(rawValue))</p>"
  }
}
