import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

/// A PDF can't do anything but be read (spec 012, FR-013, FR-017, SC-004).
@Suite(.oneAtATime)
@MainActor
struct HostilePDFSpec {

  // MARK: Internal

  @MainActor
  struct Buttons {
    @Test(arguments: ["JavaScript", "Launch", "Print"])
    func `a button does nothing`(kind: String) async throws {
      let pane = try await QuietPane(pdfs: ["page.pdf": HostilePDFSpec.data(kind), "other.pdf": SamplePDF.data()])
      let page = try #require(try pane.viewer.document?.page(at: 0))
      let button = try #require(page.annotations.first { $0.type == "Link" })
      try await pane.click(button)
      try await pane.settle()
      #expect(pane.opened.isEmpty && pane.shownName == "page.pdf" && NSApp.modalWindow == nil)
    }

    @Test
    func `the same click on a link does something`() async throws {
      let pane = try await QuietPane(pdfs: ["page.pdf": HostilePDFSpec.data("URI")])
      let page = try #require(try pane.viewer.document?.page(at: 0))
      try await pane.click(#require(page.annotations.first { $0.type == "Link" }))
      try await pane.wait { !pane.opened.isEmpty }
    }

    @Test(arguments: ["JavaScript", "Launch", "URI"])
    func `opening it sets nothing off`(kind: String) async throws {
      let pane = try await QuietPane(pdfs: ["page.pdf": HostilePDFSpec.data(kind)])
      try await pane.settle()
      #expect(pane.opened.isEmpty && pane.shownName == "page.pdf" && NSApp.modalWindow == nil)
    }
  }

  @MainActor
  struct Forms {

    // MARK: Internal

    @Test
    func `a field can't be typed in`() async throws {
      let pane = try await QuietPane(pdfs: ["form.pdf": form()])
      let page = try #require(try pane.viewer.document?.page(at: 0))
      let field = try #require(page.annotations.first { $0.type == "Widget" })
      try await pane.click(field)
      try await pane.settle()
      #expect(field.isReadOnly && !(pane.window.firstResponder is NSText))
    }

    @Test
    func `a field on a page further down is closed by the time he gets there`() async throws {
      let pane = try await QuietPane(pdfs: ["form.pdf": form(onPage: 7, of: 9)])
      try await pane.go(toPage: 7, in: "form.pdf")
      let page = try #require(try pane.viewer.document?.page(at: 6))
      try await pane.wait { page.annotations.first { $0.type == "Widget" }?.isReadOnly == true }
    }

    @Test
    func `the file is the same after all that`() async throws {
      let data = try form()
      let pane = try await QuietPane(pdfs: ["form.pdf": data])
      try await pane.find("Page", expecting: "1 of 1")
      pane.model.resize(.step(.bigger))
      pane.model.toggleThumbnails()
      try await pane.click(#require(try pane.viewer.document?.page(at: 0)?.annotations.first))
      try await pane.settle()
      #expect(try Data(contentsOf: pane.folder.file("form.pdf")) == data)
    }

    // MARK: Private

    private func form(onPage page: Int = 1, of count: Int = 1) throws -> Data {
      try SamplePDF.data(pages: (1...count).map { "Page \($0)" }) { document in
        let field = PDFAnnotation(bounds: SamplePDF.linkFrame, forType: .widget, withProperties: nil)
        field.widgetFieldType = .text
        field.fieldName = "name"
        try #require(document.page(at: page - 1)).addAnnotation(field)
      }
    }

  }

  // MARK: Private

  /// A page with a button over its top that runs this action, which also runs when the file opens. Written out by
  /// hand, since PDFKit won't make one.
  private static func data(_ kind: String) -> Data {
    let action =
      switch kind {
      case "JavaScript": "<< /S /JavaScript /JS (app.alert\\(1\\); app.launchURL\\('https://example.com/'\\);) >>"
      case "Launch": "<< /S /Launch /F (other.pdf) >>"
      case "Print": "<< /S /Named /N /Print >>"
      default: "<< /S /URI /URI (https://example.com/) >>"
      }

    let objects = [
      "<< /Type /Catalog /Pages 2 0 R /OpenAction \(action) >>",
      "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
      "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Annots [4 0 R] >>",
      "<< /Type /Annot /Subtype /Link /Rect [50 652 250 692] /Border [0 0 0] /A \(action) >>",
    ]

    var text = "%PDF-1.7\n"
    var offsets = [Int]()

    for (index, object) in objects.enumerated() {
      offsets.append(text.utf8.count)
      text += "\(index + 1) 0 obj\n\(object)\nendobj\n"
    }

    let table = text.utf8.count
    text += "xref\n0 \(objects.count + 1)\n0000000000 65535 f \n"
    text += offsets.map { String(format: "%010d 00000 n \n", $0) }.joined()
    text += "trailer\n<< /Size \(objects.count + 1) /Root 1 0 R >>\nstartxref\n\(table)\n%%EOF\n"
    return Data(text.utf8)
  }

}
