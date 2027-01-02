import Foundation

/// What a click on something in a PDF asks for. Only links lead anywhere: a script, a program or a Print button
/// is `other`, and nothing happens (spec 012, FR-010, FR-013).
public enum PDFClick: Equatable, Sendable {
  /// A place in the same PDF.
  case page(PDFPlace)

  /// A web page or a file, which may be written as a path from the PDF's folder.
  case address(URL)

  case other

  // MARK: Public

  /// The link as a note would have it, for `LinkTarget` and the status bar; nil leads nowhere. A place in the
  /// PDF is written as a note's `#id` comes: the folder holding it, and where in the page.
  public func link(in file: URL) -> URL? {
    let folder = file.deletingLastPathComponent()

    switch self {
    case .page(let place):
      return URL(string: "#\(place.fragment)", relativeTo: folder)?.absoluteURL
    case .address(let address):
      return URL(string: address.relativeString, relativeTo: folder)?.absoluteURL
    case .other:
      return nil
    }
  }
}
