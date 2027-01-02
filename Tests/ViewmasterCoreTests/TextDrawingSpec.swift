import Testing
@testable import ViewmasterCore

enum TextDrawingSpec {

  // MARK: Internal

  struct TextAsItIs {
    @Test
    func `it has no source behind it, being that itself`() {
      #expect(!plain.hasSource)
    }

    @Test
    func `a note goes above it`() {
      #expect(plain.noting(.noTable).fragment == PageNote.noTable.html + plain.fragment)
    }
  }

  struct TextInterpreted {
    @Test
    func `it always has a source behind it`() {
      #expect(TextDrawing(interpreted: "<table></table>").hasSource)
    }
  }

  // MARK: Private

  private static let plain = TextDrawing(source: "a", nil, limits: .standard)

}
