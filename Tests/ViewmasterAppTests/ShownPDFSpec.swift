import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

// MARK: - ShownPDFSpec

@Suite(.oneAtATime)
@MainActor
struct ShownPDFSpec {

  @MainActor
  struct Size {
    @Test
    func `a PDF opens with its page filling the width`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      #expect(try pane.viewer.scaleFactor == pane.viewer.scaleFactorForSizeToFit)
    }

    @Test
    func `it goes on filling the width as the pane changes`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      let before = try pane.viewer.scaleFactor
      pane.window.setContentSize(NSSize(width: 500, height: 600))
      try await pane.wait { try pane.viewer.scaleFactor < before * 0.7 }
    }

    @Test
    func `actual size is the size it would print`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      pane.model.resize(.actualSize)
      try await pane.wait { pane.drawnPercent == 100 }
      let scale = try #require(NSScreen.main).printScale
      #expect(try abs(pane.viewer.scaleFactor - scale) < 0.001)
    }

    @Test
    func `a step larger keeps the middle in view`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.go(toPage: 5, in: "report.pdf")
      let middle = try NSPoint(x: pane.viewer.clearArea.midX, y: pane.viewer.clearArea.midY)
      let before = try #require(try pane.viewer.place(at: middle))
      let size = pane.drawnPercent
      pane.model.resize(.step(.bigger))
      try await pane.wait { pane.drawnPercent != size }
      let after = try #require(try pane.viewer.place(at: middle))
      #expect(after.page == before.page && abs(after.offset.down - before.offset.down) < 2)
    }

    @Test
    func `a pinch is the window's zoom`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      let before = try #require(pane.drawnPercent)
      try pane.pinch(by: 0.5)
      try await pane.wait { pane.model.state.zoom != nil }
      #expect(try #require(pane.drawnPercent) > before * 13 / 10)
    }

    @Test
    func `a step after a pinch starts from the size it left`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      try pane.pinch(by: 0.5)
      try await pane.wait { pane.model.state.zoom != nil }
      let pinched = try #require(pane.drawnPercent)
      pane.model.resize(.step(.smaller))
      try await pane.wait { pane.drawnPercent != pinched }
      #expect(try #require(pane.drawnPercent) > pinched / 2)
    }

    @Test
    func `zoom to fit fills the width again`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      pane.model.resize(.actualSize)
      try await pane.wait { pane.drawnPercent == 100 }
      pane.model.resize(.zoomToFit)
      try await pane.wait { try pane.viewer.autoScales && pane.drawnPercent != 100 }
    }

    @Test
    func `another PDF starts at its own normal size`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3), "bill.pdf": SamplePDF.data()])
      pane.model.resize(.actualSize)
      try await pane.wait { pane.drawnPercent == 100 }
      try await pane.select("bill.pdf")
      #expect(try pane.viewer.autoScales)
    }

    @Test
    func `a screen with smaller points draws it with more of them`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(3)])
      pane.model.resize(.actualSize)
      try await pane.wait { pane.drawnPercent == 100 }
      let scale = try pane.viewer.scaleFactor
      let window = try #require(pane.window as? KeyWindow)
      window.otherScreen = SharperScreen()
      NotificationCenter.default.post(name: NSWindow.didChangeScreenNotification, object: window)
      #expect(try abs(pane.viewer.scaleFactor - scale * 2) < 0.001)
    }
  }

  @MainActor
  struct Finding {
    @Test
    func `matches are counted over all the pages`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.find("swordfish", expecting: "1 of 9")
    }

    @Test
    func `words on two lines are found together`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(2)])
      try await pane.find("sword fish", expecting: "1 of 2")
    }

    @Test
    func `the count starts from what he sees`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.go(toPage: 5, in: "report.pdf")
      try await pane.find("a swordfish", expecting: "5 of 9")
    }

    @Test
    func `a straight mark finds a curly one`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(2)])
      try await pane.find("Ken's", expecting: "1 of 2")
    }

    @Test
    func `the next match comes into view`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      try await pane.find("Page 7", expecting: "1 of 1")
      try await pane.wait { try pane.viewer.visiblePages.contains { $0.label == "7" } }
    }

    @Test
    func `the match he's on has its own color`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(2)])
      try await pane.find("Page", expecting: "1 of 2")
      let colors = try #require(try pane.viewer.highlightedSelections).map(\.color?.shown)
      #expect(colors.first == [0xFF, 0x9F, 0x0A] && colors.dropFirst().allSatisfy { $0 == [0xFF, 0xE5, 0x8A] })
    }

    @Test
    func `closing the bar takes the highlights away`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(2)])
      try await pane.find("Page", expecting: "1 of 2")
      pane.finder.close()
      try await pane.wait { try pane.viewer.highlightedSelections?.isEmpty != false }
    }

    @Test
    func `a PDF without text has no matches`() async throws {
      let pane = try await QuietPane(pdfs: ["scan.pdf": SamplePDF.data(pages: [""])])
      try await pane.find("swordfish", expecting: "Not found")
    }

    @Test
    func `a match he selected is where the count starts`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(1)])
      let page = try #require(try pane.viewer.document?.page(at: 0))
      let second = (try #require(page.string) as NSString).range(of: "sword", options: .backwards)
      try pane.viewer.setCurrentSelection(page.selection(for: second), animate: false)
      pane.finder.open()
      pane.finder.useSelection()
      try await pane.wait { pane.finder.label == "2 of 2" }
    }

    @Test
    func `a PDF that forbids copying gives nothing to search for`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.data(pages: ["swordfish"], forbidsCopying: true)])
      let page = try #require(try pane.viewer.document?.page(at: 0))
      try pane.viewer.setCurrentSelection(page.selection(for: NSRange(location: 0, length: 5)), animate: false)
      pane.finder.open()
      pane.finder.useSelection()
      try await pane.settle()
      #expect(pane.finder.text.isEmpty)
    }

    @Test
    func `the selection comes back into view`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(9)])
      let page = try #require(try pane.viewer.document?.page(at: 7))
      try pane.viewer.setCurrentSelection(page.selection(for: NSRange(location: 0, length: 5)), animate: false)
      try await pane.wait { pane.finder.canJump }
      pane.finder.jumpToSelection()
      try await pane.wait { try pane.viewer.visiblePages.contains(page) }
    }

    @Test
    func `with the bar closed, the next match is selected`() async throws {
      let pane = try await QuietPane(pdfs: ["report.pdf": SamplePDF.numbered(2)])
      try await pane.find("swordfish", expecting: "1 of 2")
      pane.finder.close()
      pane.finder.step(.next)
      try await pane.wait { try pane.viewer.currentSelection?.string == "swordfish" }
    }
  }

}

// MARK: - SharperScreen

/// The main screen, set to show twice as many points across.
private final class SharperScreen: NSScreen {
  override var frame: NSRect {
    NSScreen.main.map { NSRect(x: 0, y: 0, width: $0.frame.width * 2, height: $0.frame.height * 2) } ?? .zero
  }

  override var deviceDescription: [NSDeviceDescriptionKey: Any] {
    NSScreen.main?.deviceDescription ?? [:]
  }
}
