import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

/// The rest of what's here is tested through the pane, in `ShownPDFSpec` and `PDFCoordinatorSpec`.
@MainActor
struct PDFViewPlaceSpec {

  // MARK: Internal

  @Test
  func `a link that names no page leads nowhere`() throws {
    let view = try view()
    #expect(view.place(of: PDFDestination()) == nil)
  }

  @Test
  func `a link to another PDF's page leads nowhere`() throws {
    let view = try view()
    let other = try #require(PDFDocument(data: SamplePDF.numbered(2)))
    let destination = try PDFDestination(page: #require(other.page(at: 1)), at: NSPoint(x: 0, y: 700))
    #expect(view.place(of: destination) == nil)
  }

  @Test
  func `with no PDF, no pages are in sight`() {
    #expect(PDFView(frame: Self.frame).pagesInSight.isEmpty)
  }

  @Test
  func `with no PDF, a point has no place`() {
    #expect(PDFView(frame: Self.frame).place(at: NSPoint(x: 200, y: 200)) == nil)
  }

  // MARK: Private

  private static let frame = NSRect(x: 0, y: 0, width: 400, height: 400)

  private func view() throws -> PDFView {
    let view = PDFView(frame: Self.frame)
    view.document = try PDFDocument(data: SamplePDF.numbered(2))
    return view
  }

}
