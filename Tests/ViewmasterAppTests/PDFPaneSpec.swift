import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
@MainActor
struct PDFPaneSpec {

  @MainActor
  struct Thumbnails {
    @Test
    func `they're hidden at first`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      #expect(pane.window.views(PDFThumbnailView.self).isEmpty)
    }

    @Test
    func `shown, they're beside the PDF, which fills what's left`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      pane.model.toggleThumbnails()
      try await pane.wait { try pane.window.views(PDFThumbnailView.self).first?.frame.width == pane.viewer.frame.minX }
      #expect(try pane.viewer.frame.maxX == pane.viewer.superview?.bounds.maxX)
    }

    @Test
    func `hidden again, the PDF has the room back`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)], state: WindowState(showsThumbnails: true))
      pane.model.toggleThumbnails()
      try await pane.wait { try pane.window.views(PDFThumbnailView.self).isEmpty && pane.viewer.frame.minX == 0 }
    }

    @Test
    func `another PDF starts without them, and Back brings them back`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3), "other.pdf": SamplePDF.data()])
      pane.model.toggleThumbnails()
      try await pane.wait { !pane.window.views(PDFThumbnailView.self).isEmpty }
      try await pane.select("other.pdf")
      try await pane.wait { pane.window.views(PDFThumbnailView.self).isEmpty }
      pane.model.navigator.go(.back)
      try await pane.waitToShow("report.pdf")
      try await pane.wait { !pane.window.views(PDFThumbnailView.self).isEmpty }
    }

    @Test
    func `the page he's on is marked as they appear`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      pane.model.toggleThumbnails()
      try await pane.wait { pane.window.views(PDFThumbnailView.self).first?.selectedPages?.map(\.label) == ["1"] }
    }

    @Test
    func `the strip marks the page he's on`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)], state: WindowState(showsThumbnails: true))
      try await pane.go(toPage: 6, in: "report.pdf")
      let strip = try #require(pane.window.views(PDFThumbnailView.self).first)
      let problem = {
        "It marks \(strip.selectedPages?.compactMap(\.label) ?? []), with page \(strip.pdfView?.currentPage?.label ?? "none") "
          + "showing. It's \(strip.window == nil ? "gone from" : "in") the window."
      }

      try await pane.wait(problem: problem) { strip.selectedPages?.map(\.label) == ["6"] }
    }
  }

  @MainActor
  struct Bars {
    @Test
    func `the PDF runs under the bars, and its pages stop clear of them`() {
      let pane = PDFPane(theme: .github)
      pane.frame = NSRect(x: 0, y: 0, width: 600, height: 400)
      pane.covered = NSEdgeInsets(top: 0, left: 0, bottom: 50, right: 0)
      pane.layoutSubtreeIfNeeded()
      #expect(pane.viewer.frame == pane.bounds && pane.viewer.clearArea.minY == 50)
    }

    @Test
    func `bars the window has counted already aren't counted again`() {
      let pane = PDFPane(theme: .github)
      pane.frame = NSRect(x: 0, y: 0, width: 600, height: 400)
      pane.additionalSafeAreaInsets = NSEdgeInsets(top: 0, left: 0, bottom: 50, right: 0)
      pane.covered = NSEdgeInsets(top: 0, left: 0, bottom: 50, right: 0)
      pane.layoutSubtreeIfNeeded()
      #expect(pane.viewer.clearArea.minY == 50)
    }

    @Test
    func `the strip stops at them`() throws {
      let pane = PDFPane(theme: .github)
      pane.frame = NSRect(x: 0, y: 0, width: 600, height: 400)
      pane.covered = NSEdgeInsets(top: 30, left: 0, bottom: 50, right: 0)
      pane.showsThumbnails = true
      pane.layoutSubtreeIfNeeded()
      let strip = try #require(pane.strip)
      #expect([strip.frame.minY, strip.frame.maxY] == [50, 370])
    }
  }

}
