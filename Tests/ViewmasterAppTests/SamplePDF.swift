import AppKit
import PDFKit
import Testing

/// PDFs made on the spot, so no test needs one from disk. Core's tests have blank ones of their own; these have
/// text to find and things to click.
@MainActor
enum SamplePDF {

  // MARK: Internal

  static let linkFrame = CGRect(x: 50, y: 652, width: 200, height: 40)

  /// A page for each of `pages`, with its lines of text from the top down. `edit` adds to it what drawing can't:
  /// links, fields and the like. A `background` is painted over each page first, as a scan's picture is.
  static func data(
    pages: [String] = ["Page one"],
    size: CGSize = CGSize(width: 612, height: 792),
    background: CGColor? = nil,
    password: String? = nil,
    forbidsCopying: Bool = false,
    edit: ((PDFDocument) throws -> Void)? = nil,
  ) throws -> Data {
    let data = NSMutableData()
    var box = CGRect(origin: .zero, size: size)
    var options = [CFString: Any]()

    if let password {
      options[kCGPDFContextUserPassword] = password
    }

    if password != nil || forbidsCopying {
      options[kCGPDFContextOwnerPassword] = "owner"
      options[kCGPDFContextAllowsCopying] = !forbidsCopying
    }

    let consumer = try #require(CGDataConsumer(data: data))
    let context = try #require(CGContext(consumer: consumer, mediaBox: &box, options as CFDictionary))

    for text in pages {
      context.beginPage(mediaBox: &box)

      if let background {
        context.setFillColor(background)
        context.fill(box)
      }

      draw(text, in: context, height: size.height)
      context.endPage()
    }

    context.closePDF()

    guard let edit else {
      return data as Data
    }

    let document = try #require(PDFDocument(data: data as Data))
    try edit(document)
    return try #require(document.dataRepresentation())
  }

  /// This many pages that say which they are: "Page 1 of text", and a line that's the same on all of them.
  static func numbered(_ count: Int) throws -> Data {
    try data(pages: (1...count).map { "Page \($0) of text\na swordfish\nand Ken’s sword\nfish" })
  }

  /// A rectangle that does something when it's clicked, 100 points down the page.
  static func link(_ action: PDFAction?) -> PDFAnnotation {
    let link = PDFAnnotation(bounds: linkFrame, forType: .link, withProperties: nil)
    link.action = action
    return link
  }

  // MARK: Private

  private static func draw(_ text: String, in context: CGContext, height: Double) {
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)

    for (index, line) in text.split(separator: "\n").enumerated() {
      (line as NSString).draw(
        at: NSPoint(x: 50, y: height - 60 - Double(index) * 20),
        withAttributes: [.font: NSFont.systemFont(ofSize: 13), .foregroundColor: NSColor.black],
      )
    }

    NSGraphicsContext.restoreGraphicsState()
  }

}
