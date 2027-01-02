import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@MainActor
enum TintedPDFDocumentSpec {

  // MARK: Internal

  @MainActor
  struct Paper {
    @Test
    func `white paper is the tint`() throws {
      #expect(try TintedPDFDocumentSpec.corners(paper: Theme.github.darkPaper) == [0xE6, 0xE5, 0xE3])
    }

    @Test
    func `without a tint it's as it was made`() throws {
      #expect(try TintedPDFDocumentSpec.corners(paper: nil) == [0xFF, 0xFF, 0xFF])
    }

    @Test
    func `a picture on the page keeps its own colors`() throws {
      let picture = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
      #expect(try TintedPDFDocumentSpec.corners(paper: Theme.github.darkPaper, under: picture) == [0xFF, 0xFF, 0xFF])
    }

    @Test(arguments: [90, 180, 270])
    func `a turned and trimmed page is tinted to its edges`(rotation: Int) throws {
      let color = try TintedPDFDocumentSpec.corners(paper: Theme.github.darkPaper) { page in
        page.rotation = rotation
        page.setBounds(CGRect(x: 100, y: 100, width: 200, height: 300), for: .cropBox)
      }

      #expect(color == [0xE6, 0xE5, 0xE3])
    }
  }

  @Suite(.oneAtATime)
  @MainActor
  struct InThePane {
    @Test
    func `dark mode tints the PDF that's showing`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.data()], isDark: false)
      let document = try #require(try pane.viewer.document as? TintedPDFDocument)
      let light = document.paper
      pane.window.appearance = NSAppearance(named: .darkAqua)
      try await pane.wait { document.paper == Theme.github.darkPaper }
      #expect(light == nil)
    }

    @Test
    func `a PDF opened in dark mode starts out tinted`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.data()], isDark: true)
      #expect(try (pane.viewer.document as? TintedPDFDocument)?.paper == Theme.github.darkPaper)
    }
  }

  // MARK: Private

  /// The color in all four corners of a page that's blank but for `picture`, which covers it; nil when they differ.
  private static func corners(
    paper: ViewmasterCore.RGBColor?,
    under picture: CGColor? = nil,
    edit: (PDFPage) -> Void = { _ in },
  ) throws -> [Int]? {
    let document = try #require(try TintedPDFDocument(data: SamplePDF.data(pages: [""], background: picture)))
    document.paper = paper
    let page = try #require(document.page(at: 0))
    edit(page)

    let box = page.bounds(for: .cropBox)
    let isTurned = page.rotation % 180 != 0
    let width = Int(isTurned ? box.height : box.width)
    let height = Int(isTurned ? box.width : box.height)

    let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))

    let context = try #require(CGContext(
      data: nil,
      width: width,
      height: height,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: space,
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))

    context.setFillColor(.white)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    page.draw(with: .cropBox, to: context)

    let pixels = try #require(context.data).assumingMemoryBound(to: UInt8.self)
    let places = [(2, 2), (width - 3, 2), (2, height - 3), (width - 3, height - 3)]

    let colors = Set(places.map { x, y in
      (0..<3).map { Int(pixels[y * context.bytesPerRow + x * 4 + $0]) }
    })

    return colors.count == 1 ? colors.first : nil
  }

}
