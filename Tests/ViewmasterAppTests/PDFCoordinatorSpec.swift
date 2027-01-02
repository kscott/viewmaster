import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
@MainActor
struct PDFCoordinatorSpec {

  @MainActor
  struct Place {
    @Test
    func `going back to a note and forward again keeps the page and the size`() async throws {
      let pane = try await QuietPane(files: ["note.md": "# Note"], pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.go(toPage: 5, in: "report.pdf")
      pane.model.resize(.actualSize)
      try await pane.wait { pane.drawnPercent == 100 }
      let place = try pane.viewer.place(at: pane.viewer.clearCorner)
      try await pane.select("note.md")
      pane.model.navigator.go(.back)
      try await pane.waitToShow("report.pdf")
      try await pane.wait { try pane.viewer.place(at: pane.viewer.clearCorner)?.page == place?.page && pane.drawnPercent == 100 }
    }

    @Test
    func `opening Viewmaster again returns to the page`() async throws {
      let place = PagePosition.inPDF(PDFPlace(page: 4, down: 200))
      let state = WindowState(place: PagePlace(file: URL(filePath: "/"), position: place))
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)], state: state)
      try await pane.waitToShow(page: 5)
      #expect(try abs(#require(try pane.shownDown) - 200) < 2)
    }

    @Test
    func `a link from a note can name the page`() async throws {
      let pane = try await QuietPane(files: ["note.md": "# Note"], pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.select("note.md")
      let link = try #require(URL(string: pane.folder.file("report.pdf").absoluteString + "#page=3"))
      pane.model.navigator.follow(link, from: pane.folder.file("note.md"))
      try await pane.waitToShow("report.pdf")
      try await pane.waitToShow(page: 3)
    }

    @Test
    func `the window remembers where he stopped scrolling`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.go(toPage: 6, in: "report.pdf")
      try await pane.wait { pane.model.state.place?.position == .inPDF(PDFPlace(page: 5)) }
    }
  }

  @MainActor
  struct Saves {
    @Test
    func `a new version shows at the page he's on`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.go(toPage: 5, in: "report.pdf")
      try SamplePDF.numbered(12).write(to: pane.folder.file("report.pdf"))
      try await pane.wait { try pane.viewer.document?.pageCount == 12 && !pane.model.loader.isPageBusy }
      try await pane.waitToShow(page: 5)
    }

    @Test
    func `a version that ends before his page shows its last one`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.go(toPage: 8, in: "report.pdf")
      try SamplePDF.numbered(3).write(to: pane.folder.file("report.pdf"))
      try await pane.wait { try pane.viewer.document?.pageCount == 3 && pane.viewer.visiblePages.last?.label == "3" }
    }

    @Test
    func `find counts again in the new version and leaves the page alone`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      try await pane.find("a swordfish", expecting: "1 of 3")
      try SamplePDF.numbered(5).write(to: pane.folder.file("report.pdf"))
      try await pane.wait { pane.finder.label == "1 of 5" }
      #expect(try pane.shownPage == 1)
    }

    @Test
    func `a half-written file leaves the last good version showing, then is tried again`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(2)])
      try Data("%PDF-1.7 half".utf8).write(to: pane.folder.file("report.pdf"))

      // Long enough for the folder's watcher to have seen it.
      try await Task.sleep(for: .seconds(1))
      let kept = try pane.viewer.document?.pageCount
      try SamplePDF.numbered(4).write(to: pane.folder.file("report.pdf"))
      try await pane.wait { try pane.viewer.document?.pageCount == 4 }
      #expect(kept == 2)
    }

    @Test
    func `a file that stays broken says so`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(2)])
      try Data("%PDF-1.7 half".utf8).write(to: pane.folder.file("report.pdf"))
      try await pane.wait { pane.model.page == nil }
    }
  }

  @MainActor
  struct Loading {

    // MARK: Internal

    @Test
    func `a PDF replaced before it was ready isn't shown`() async throws {
      let (coordinator, viewer) = begun()
      try coordinator.show(page("first.pdf", SamplePDF.data()))
      viewer.frame = .zero
      try coordinator.show(page("second.pdf", SamplePDF.data()))
      try await Task.sleep(for: .milliseconds(100))
      #expect(viewer.isHidden)
    }

    @Test
    func `what PDFKit can't read doesn't leave the pane waiting`() async throws {
      let (coordinator, viewer) = begun()
      coordinator.show(page("damaged.pdf", Data("not a PDF".utf8)))
      try await Wait.until { !viewer.isHidden }
    }

    // MARK: Private

    private func begun() -> (coordinator: PDFCoordinator, viewer: GuardedPDFView) {
      let finder = PageFinder(pasteboard: FindPasteboard(board: .withUniqueName()))
      let coordinator = PDFCoordinator(finder: finder, navigator: PageNavigator())
      let viewer = GuardedPDFView(frame: NSRect(x: 0, y: 0, width: 400, height: 400))
      coordinator.begin(with: viewer, theme: .github)
      return (coordinator, viewer)
    }

    private func page(_ name: String, _ data: Data) -> RenderedPage {
      let file = URL(filePath: "/").appending(path: name)
      return RenderedPage(
        id: PageID(item: file, form: .page),
        contents: .pdf(version: "1", data: data, password: nil),
        file: file,
      )
    }

  }

}
