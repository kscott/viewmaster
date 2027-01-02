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
}
