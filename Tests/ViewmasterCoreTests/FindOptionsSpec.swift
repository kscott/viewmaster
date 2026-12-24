import Testing
@testable import ViewmasterCore

enum FindOptionsSpec {
  struct Defaults {
    @Test
    func `a search starts out ignoring case`() {
      #expect(FindOptions().ignoresCase)
    }

    @Test
    func `a search starts out wrapping around`() {
      #expect(FindOptions().wrapsAround)
    }

    @Test
    func `a search starts out matching anywhere in a word`() {
      #expect(FindOptions().match == .contains)
    }
  }
}
