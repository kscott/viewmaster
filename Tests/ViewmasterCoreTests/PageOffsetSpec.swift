import Testing
@testable import ViewmasterCore

enum PageOffsetSpec {
  struct Reporting {
    @Test
    func `the distances scrolled are kept as reported`() {
      let offset = PageOffset(down: 412.5, across: 30)

      #expect([offset.down, offset.across] == [412.5, 30])
    }

    @Test
    func `a page pulled past its edges is at them`() {
      #expect(PageOffset(down: -30, across: -4) == .start)
    }

    @Test(arguments: [Double.nan, .infinity])
    func `a distance that isn't a real number is the edge`(distance: Double) {
      #expect(PageOffset(down: distance, across: distance) == .start)
    }
  }
}
