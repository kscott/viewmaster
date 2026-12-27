import Foundation

// MARK: - PictureFragment

/// A picture file as an image on the page.
enum PictureFragment {

  // MARK: Internal

  /// An SVG. Its data is in the page, so an edit to the file changes the page; and as an image, scripts
  /// in it don't run (spec 007, FR-014).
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

    return image(name: name, source: "data:image/svg+xml;base64,\(data.base64EncodedString())")
  }

  /// A bitmap, loaded by its address: a photo's data is too big to hold in the page. The address has the
  /// file's version in it, so a saved change changes the page (spec 008).
  static func html(at address: URL, name: String) -> String {
    image(name: name, source: address.absoluteString, attributes: " data-pixels")
  }

  // MARK: Private

  private static func image(name: String, source: String, attributes: String = "") -> String {
    "<img class=\"viewmaster-picture\"\(attributes) alt=\"\(HTMLText.escaped(name))\" src=\"\(HTMLText.escaped(source))\">"
  }

}

// MARK: - PictureProblem

/// Why a picture can't be drawn.
enum PictureProblem: Error, Equatable {
  case broken(line: Int)
  case notSVG
  case notBitmap

  /// In words for the window.
  var reason: String {
    switch self {
    case .broken(let line): "It isn’t a complete SVG: something is wrong on line \(line)."
    case .notSVG: "It isn’t an SVG picture."
    case .notBitmap: "There’s no picture in it that can be drawn."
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
