import Testing
@testable import ViewmasterCore

enum PageNoteSpec {
  struct Markup {
    @Test
    func `a note is a paragraph of its own on the page`() {
      #expect(PageNote.noTable.html == "<p class=\"viewmaster-page-note\">\(PageNote.noTable.rawValue)</p>")
    }
  }
}
