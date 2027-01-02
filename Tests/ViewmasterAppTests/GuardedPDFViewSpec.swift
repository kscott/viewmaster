import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
@MainActor
struct GuardedPDFViewSpec {

  // MARK: Internal

  @MainActor
  struct Clicks {
    @Test
    func `a link to one of its pages goes there, and Back returns`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      let link = try SamplePDF.link(PDFActionGoTo(destination: destination(page: 6, in: pane)))
      try pane.add(link)
      try await pane.click(link)
      try await pane.waitToShow(page: 6)
      pane.model.navigator.go(.back)
      try await pane.waitToShow(page: 1)
    }

    @Test
    func `a link made the older way goes there too`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      let link = SamplePDF.link(nil)
      link.destination = try destination(page: 6, in: pane)
      try pane.add(link)
      try await pane.click(link)
      try await pane.waitToShow(page: 6)
    }

    @Test
    func `a place down a page is where it goes`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      let page = try #require(try pane.viewer.document?.page(at: 5))
      let link = SamplePDF.link(PDFActionGoTo(destination: PDFDestination(page: page, at: NSPoint(x: 0, y: 492))))
      try pane.add(link)
      try await pane.click(link)
      try await pane.waitToShow(page: 6)
      #expect(try abs(#require(try pane.shownDown) - 300) < 2)
    }

    @Test
    func `a web address goes to his browser`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.data()])
      let address = try #require(URL(string: "https://example.com/"))
      let link = SamplePDF.link(PDFActionURL(url: address))
      try pane.add(link)
      try await pane.click(link)
      try await pane.wait { pane.opened == [address] }
    }

    @Test
    func `another PDF opens at the page the link names`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.data(), "other.pdf": SamplePDF.numbered(5)])
      let other = pane.folder.file("other.pdf")
      let link = SamplePDF.link(PDFActionRemoteGoTo(pageIndex: 2, at: .zero, fileURL: other))
      try pane.add(link)
      try await pane.click(link)
      try await pane.waitToShow("other.pdf")
      try await pane.waitToShow(page: 3)
    }
  }

  @MainActor
  struct Pointing {
    @Test
    func `the status bar names the page a link goes to`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      let link = try SamplePDF.link(PDFActionGoTo(destination: destination(page: 6, in: pane)))
      try pane.add(link)
      try pane.point(at: link)
      #expect(pane.model.navigator.statusLine?.text == "Page 6")
    }

    @Test
    func `it's gone once the pointer is`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      let before = pane.model.navigator.statusLine
      let link = try SamplePDF.link(PDFActionGoTo(destination: destination(page: 6, in: pane)))
      try pane.add(link)
      try pane.point(at: link)
      try pane.viewer.mouseExited(with: pane.mouse(.mouseMoved, at: .zero))
      #expect(pane.model.navigator.statusLine == before)
    }

    @Test
    func `a button that does nothing here says nothing`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.data()])
      let before = pane.model.navigator.statusLine
      let link = SamplePDF.link(PDFActionNamed(name: .print))
      try pane.add(link)
      try pane.point(at: link)
      #expect(pane.model.navigator.statusLine == before)
    }
  }

  @MainActor
  struct RightClick {
    @Test
    func `the menu ends with Copy, without sizes and layouts of its own`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.data(pages: ["swordfish"])])
      let page = try #require(try pane.viewer.document?.page(at: 0))
      let word = try #require(page.selection(for: NSRange(location: 0, length: 5)))
      let bounds = word.bounds(for: page)
      let place = try pane.viewer.convert(pane.viewer.convert(NSPoint(x: bounds.midX, y: bounds.midY), from: page), to: nil)
      let menu = try pane.viewer.menu(for: pane.mouse(.rightMouseDown, at: place))
      #expect(menu?.items.last?.action == #selector(NSText.copy(_:)))
    }

    @Test
    func `away from text there's no menu`() async throws {
      let pane = try await QuietPane(pdfs: ["scan.pdf": SamplePDF.data(pages: [""])])
      #expect(try pane.viewer.menu(for: pane.mouse(.rightMouseDown, at: NSPoint(x: 400, y: 300))) == nil)
    }
  }

  // MARK: Private

  private static func destination(page: Int, in pane: QuietPane) throws -> PDFDestination {
    try PDFDestination(
      page: #require(try pane.viewer.document?.page(at: page - 1)),
      at: NSPoint(x: kPDFDestinationUnspecifiedValue, y: kPDFDestinationUnspecifiedValue),
    )
  }

}
