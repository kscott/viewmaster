import Foundation
import Testing
@testable import ViewmasterCore

enum PagePlaceSpec {

  // MARK: Internal

  struct Storing {
    @Test(arguments: [
      PagePosition.scrolled(PageOffset(down: 412.5, across: 30)),
      .inPDF(PDFPlace(page: 11, down: 412.5, across: 30)),
    ])
    func `a place survives being stored and read back`(position: PagePosition) throws {
      let place = PagePlace(file: note, position: position)
      let stored = try JSONEncoder().encode(place)

      #expect(try JSONDecoder().decode(PagePlace.self, from: stored) == place)
    }

    @Test
    func `a place stored before pages scrolled across is at the left edge`() throws {
      let stored = Data("{\"file\":\"file:///Users/ken/Notes/plan.md\",\"offset\":412.5}".utf8)

      #expect(try JSONDecoder().decode(PagePlace.self, from: stored).position == .scrolled(PageOffset(down: 412.5)))
    }
  }

  struct Restoring {
    @Test
    func `the same file goes back to where it was`() {
      #expect(PagePlace(file: note, position: position).position(for: note) == position)
    }

    @Test
    func `another file has no place to go back to`() {
      let other = URL(fileURLWithPath: "/Users/ken/Notes/todo.md")

      #expect(PagePlace(file: note, position: position).position(for: other) == nil)
    }

    @Test
    func `with no file showing there is no place to go back to`() {
      #expect(PagePlace(file: note, position: position).position(for: nil) == nil)
    }
  }

  // MARK: Private

  private static let note = URL(fileURLWithPath: "/Users/ken/Notes/plan.md")
  private static let position = PagePosition.scrolled(PageOffset(down: 412.5))

}
