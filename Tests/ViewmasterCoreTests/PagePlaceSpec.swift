import Foundation
import Testing
@testable import ViewmasterCore

enum PagePlaceSpec {

  // MARK: Internal

  struct Storing {
    @Test
    func `a place survives being stored and read back`() throws {
      let place = PagePlace(file: note, offset: PageOffset(down: 412.5, across: 30))
      let stored = try JSONEncoder().encode(place)

      #expect(try JSONDecoder().decode(PagePlace.self, from: stored) == place)
    }

    @Test
    func `a place stored before pages scrolled across is at the left edge`() throws {
      let stored = Data("{\"file\":\"file:///Users/ken/Notes/plan.md\",\"offset\":412.5}".utf8)

      #expect(try JSONDecoder().decode(PagePlace.self, from: stored).offset == PageOffset(down: 412.5))
    }
  }

  struct Restoring {
    @Test
    func `the same file goes back to where it was`() {
      #expect(PagePlace(file: note, offset: offset).offset(for: note) == offset)
    }

    @Test
    func `another file has no place to go back to`() {
      let other = URL(fileURLWithPath: "/Users/ken/Notes/todo.md")

      #expect(PagePlace(file: note, offset: offset).offset(for: other) == nil)
    }

    @Test
    func `with no file showing there is no place to go back to`() {
      #expect(PagePlace(file: note, offset: offset).offset(for: nil) == nil)
    }
  }

  // MARK: Private

  private static let note = URL(fileURLWithPath: "/Users/ken/Notes/plan.md")
  private static let offset = PageOffset(down: 412.5)

}
