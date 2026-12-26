import Testing
@testable import ViewmasterCore

enum PageStartSpec {
  struct FromALink {
    @Test
    func `a link that names a heading starts there`() {
      #expect(PageStart(heading: "ports") == .heading(id: "ports"))
    }

    @Test
    func `a link that names none starts at the top`() {
      #expect(PageStart(heading: nil) == .top)
    }
  }
}
