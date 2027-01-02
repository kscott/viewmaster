import Testing
@testable import ViewmasterCore

enum SizeCommandSpec {

  // MARK: Internal

  struct Titles {
    @Test(arguments: [
      (SizeCommand.actualSize, "Actual Size"),
      (.step(.bigger), "Make Text Bigger"),
      (.step(.smaller), "Make Text Smaller"),
      (.zoomToFit, "Zoom to Fit"),
    ])
    func `on a page of text, and with none showing, the items name the text`(command: SizeCommand, title: String) {
      #expect([.text, nil].map(command.title) == [title, title])
    }

    @Test(arguments: [
      (SizeCommand.actualSize, "Actual Size"),
      (.step(.bigger), "Zoom In"),
      (.step(.smaller), "Zoom Out"),
      (.zoomToFit, "Zoom to Fit"),
    ])
    func `on a picture, an HTML page and a PDF they zoom`(command: SizeCommand, title: String) {
      #expect([.picture(.bitmap), .page, .pdf].map(command.title) == [title, title, title])
    }
  }

  struct OnAPDF {
    @Test
    func `zooming in steps from the size it's drawn at, a pinch's included`() {
      #expect(applied(.step(.bigger), to: WindowState(), .pdf, drawnPercent: 160)?.zoom == .percent(200))
    }

    @Test
    func `actual size is the size it would print`() {
      #expect(applied(.actualSize, to: WindowState(), .pdf, drawnPercent: 160)?.zoom == .percent(100))
    }

    @Test
    func `a PDF that fills the width at the size it would print is already there`() {
      #expect(applied(.actualSize, to: WindowState(), .pdf, drawnPercent: 100) == nil)
    }

    @Test
    func `actual size does nothing twice, though the PDF hasn't been drawn again yet`() {
      #expect(applied(.actualSize, to: WindowState(zoom: .percent(100)), .pdf, drawnPercent: 160) == nil)
    }

    @Test
    func `zoom to fit fills the width again`() {
      #expect(applied(.zoomToFit, to: WindowState(zoom: .percent(160)), .pdf)?.zoom == .automatic)
    }

    @Test
    func `a PDF that fills the width already does`() {
      #expect(applied(.zoomToFit, to: WindowState(), .pdf) == nil)
    }
  }

  struct Tips {
    @Test
    func `a tip is the title in sentence case`() {
      let command = SizeCommand.step(.bigger)
      #expect([.text, .picture(.bitmap)].map(command.tip) == ["Make text bigger", "Zoom in"])
    }
  }

  struct OnText {
    @Test
    func `bigger makes the text bigger`() {
      #expect(applied(.step(.bigger), to: WindowState(), .text)?.textSize == TextSize(percent: 115))
    }

    @Test
    func `the biggest text can't be made bigger`() {
      #expect(applied(.step(.bigger), to: WindowState(textSize: TextSize(percent: 200)), .text) == nil)
    }

    @Test
    func `actual size puts the text back to normal`() {
      #expect(applied(.actualSize, to: WindowState(textSize: TextSize(percent: 150)), .text)?.textSize == .normal)
    }

    @Test(arguments: [SizeCommand.actualSize, .zoomToFit])
    func `text at its normal size has nothing to go back to, and never anything to fit`(command: SizeCommand) {
      #expect(applied(command, to: WindowState(), .text) == nil)
    }
  }

  struct OnAnHTMLPage {
    @Test
    func `zooming in goes by the text's steps, and leaves the source's text alone`() {
      #expect(applied(.step(.bigger), to: WindowState(), .page) == WindowState(pageZoom: TextSize(percent: 115)))
    }

    @Test
    func `actual size puts a zoomed page back`() {
      #expect(applied(.actualSize, to: WindowState(pageZoom: TextSize(percent: 150)), .page)?.pageZoom == .normal)
    }

    @Test(arguments: [SizeCommand.actualSize, .zoomToFit])
    func `a page that isn't zoomed has nothing to go back to, and never anything to fit`(command: SizeCommand) {
      #expect(applied(command, to: WindowState(textSize: TextSize(percent: 150)), .page) == nil)
    }
  }

  struct OnAPicture {
    @Test
    func `zooming in steps from the size it's drawn at`() {
      #expect(applied(.step(.bigger), to: WindowState(), .picture(.bitmap), drawnPercent: 16)?.zoom == .percent(20))
    }

    @Test
    func `until the page says how large it's drawn there's nothing to step from`() {
      #expect(applied(.step(.bigger), to: WindowState(), .picture(.bitmap)) == nil)
    }

    @Test
    func `a zoom leaves the text size alone`() {
      let state = WindowState(textSize: TextSize(percent: 150))

      #expect(applied(.zoomToFit, to: state, .picture(.svg))?.textSize == TextSize(percent: 150))
    }

    @Test
    func `actual size is full size`() {
      #expect(applied(.actualSize, to: WindowState(), .picture(.bitmap), drawnPercent: 14)?.zoom == .percent(100))
    }

    @Test
    func `a small picture that opened at full size is already there`() {
      #expect(applied(.actualSize, to: WindowState(), .picture(.bitmap), drawnPercent: 100) == nil)
    }

    @Test
    func `an SVG's actual size fits the window, whatever it's drawn at`() {
      #expect(applied(.actualSize, to: WindowState(), .picture(.svg), drawnPercent: 100)?.zoom == .fit)
    }

    @Test(arguments: [SizeCommand.actualSize, .zoomToFit])
    func `an SVG that fits the window already does`(command: SizeCommand) {
      #expect(applied(command, to: WindowState(zoom: .fit), .picture(.svg), drawnPercent: 340) == nil)
    }

    @Test
    func `zoom to fit fits a zoomed picture`() {
      #expect(applied(.zoomToFit, to: WindowState(zoom: .percent(100)), .picture(.bitmap))?.zoom == .fit)
    }
  }

  // MARK: Private

  private static func applied(
    _ command: SizeCommand,
    to state: WindowState,
    _ sizing: PageSizing,
    drawnPercent: Double? = nil,
  ) -> WindowState? {
    command.applied(to: state, sizing: sizing, drawnPercent: drawnPercent)
  }

}
