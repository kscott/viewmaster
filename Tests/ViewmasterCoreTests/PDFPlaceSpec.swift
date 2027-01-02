import Testing
@testable import ViewmasterCore

enum PDFPlaceSpec {
  struct OutOfReach {
    @Test
    func `a place past the end is the top of the last page`() {
      #expect(PDFPlace(page: 40, down: 300).within(pageCount: 12) == PDFPlace(page: 11))
    }

    @Test
    func `a place in the last page stays where it is`() {
      #expect(PDFPlace(page: 11, down: 300).within(pageCount: 12) == PDFPlace(page: 11, down: 300))
    }

    @Test
    func `a page before the first is the first`() {
      #expect(PDFPlace(page: -3) == PDFPlace(page: 0))
    }

    @Test(arguments: [-20, Double.nan, .infinity])
    func `a point off the page, or nowhere, is at its edge`(distance: Double) {
      #expect(PDFPlace(page: 2, down: distance, across: distance) == PDFPlace(page: 2))
    }
  }

  struct InLinks {
    @Test(arguments: [
      ("page=3", PDFPlace(page: 2)),
      ("page=3&view=FitH,500", PDFPlace(page: 2, down: 500)),
      ("zoom=50&page=3", PDFPlace(page: 2)),
      ("page=3&view=Fit", PDFPlace(page: 2)),
      ("page=3&view=FitH,low", PDFPlace(page: 2)),
    ])
    func `a link names a page as browsers have it, and maybe how far down`(fragment: String, place: PDFPlace) {
      #expect(PDFPlace(fragment: fragment) == place)
    }

    @Test(arguments: ["", "ports", "page", "page=", "page=two", "page=0", "page=-1", "pages=3", "page=99999999999999999999"])
    func `anything else names no page`(fragment: String) {
      #expect(PDFPlace(fragment: fragment) == nil)
    }

    @Test(arguments: [PDFPlace(page: 0), PDFPlace(page: 11, down: 412.5)])
    func `a place written in a link reads back the same`(place: PDFPlace) {
      #expect(PDFPlace(fragment: place.fragment) == place)
    }
  }
}
