import Foundation

// MARK: - PictureFragment

/// An SVG as a picture. Its data is in the page, so an edit to the file changes the page; and as an
/// image, scripts in it don't run (spec 007, FR-014).
enum PictureFragment {
  static func html(from svg: String, name: String) throws(PictureProblem) -> String {
    let data = Data(svg.utf8)
    let checker = PictureChecker()
    let parser = XMLParser(data: data)
    parser.shouldProcessNamespaces = true
    parser.delegate = checker

    guard parser.parse() else {
      throw .broken(line: parser.lineNumber)
    }

    guard checker.isPicture else {
      throw .notSVG
    }

    let source = "data:image/svg+xml;base64,\(data.base64EncodedString())"
    return "<img class=\"viewmaster-picture\" alt=\"\(HTMLText.escaped(name))\" src=\"\(source)\">"
  }
}

// MARK: - PictureProblem

/// Why an SVG can't be drawn.
enum PictureProblem: Error, Equatable {
  case broken(line: Int)
  case notSVG

  /// In words for the window.
  var reason: String {
    switch self {
    case .broken(let line): "It isn’t a complete SVG: something is wrong on line \(line)."
    case .notSVG: "It isn’t an SVG picture."
    }
  }
}

// MARK: - PictureChecker

/// Notes whether a document's outermost element is an SVG's; WebKit draws nothing for any other.
private final class PictureChecker: NSObject, XMLParserDelegate {

  // MARK: Internal

  var isPicture: Bool {
    outermost == "http://www.w3.org/2000/svg svg"
  }

  func parser(
    _: XMLParser,
    didStartElement name: String,
    namespaceURI: String?,
    qualifiedName _: String?,
    attributes _: [String: String],
  ) {
    outermost = outermost ?? "\(namespaceURI ?? "") \(name)"
  }

  // MARK: Private

  private var outermost: String?

}
