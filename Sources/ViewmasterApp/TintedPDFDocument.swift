import PDFKit
import Synchronization
import ViewmasterCore

// MARK: - TintedPDFDocument

/// A PDF whose white paper can be tinted, as it is in dark mode (spec 012, FR-004).
final class TintedPDFDocument: PDFDocument {

  // MARK: Internal

  /// What white paper is now; nil leaves the pages as they were made. Locked, since PDFKit draws pages in
  /// pieces, off the main thread.
  var paper: ViewmasterCore.RGBColor? {
    get { tint.withLock(\.self) }
    set { tint.withLock { $0 = newValue } }
  }

  override var pageClass: AnyClass {
    TintedPDFPage.self
  }

  // MARK: Private

  private let tint = Mutex<ViewmasterCore.RGBColor?>(nil)

}

// MARK: - TintedPDFPage

/// A page on paper of its document's tint. What's drawn on it, pictures included, keeps its own colors.
private final class TintedPDFPage: PDFPage {
  override func draw(with box: PDFDisplayBox, to context: CGContext) {
    if let paper = (document as? TintedPDFDocument)?.paper {
      context.saveGState()
      transform(context, for: box)
      context.setFillColor(CGColor(srgbRed: paper.red, green: paper.green, blue: paper.blue, alpha: 1))
      context.fill(bounds(for: box))
      context.restoreGState()
    }

    super.draw(with: box, to: context)
  }
}
