import Foundation
import Testing
@testable import ViewmasterCore

enum PagePlaceSpec {

  // MARK: Internal

  struct Storing {
    @Test
    func `the distance scrolled is kept as reported`() {
      #expect(PagePlace(file: note, offset: 412.5).offset == 412.5)
    }

    @Test
    func `a page pulled past its top is at the top`() {
      #expect(PagePlace(file: note, offset: -30).offset == 0)
    }

    @Test(arguments: [Double.nan, .infinity])
    func `a distance that isn't a real number is the top`(offset: Double) {
      #expect(PagePlace(file: note, offset: offset).offset == 0)
    }
  }

  struct Restoring {
    @Test
    func `the same file goes back to where it was`() {
      #expect(PagePlace(file: note, offset: 412.5).offset(for: note) == 412.5)
    }

    @Test
    func `another file has no place to go back to`() {
      let other = URL(fileURLWithPath: "/Users/ken/Notes/todo.md")

      #expect(PagePlace(file: note, offset: 412.5).offset(for: other) == nil)
    }

    @Test
    func `with no file showing there is no place to go back to`() {
      #expect(PagePlace(file: note, offset: 412.5).offset(for: nil) == nil)
    }
  }

  // MARK: Private

  private static let note = URL(fileURLWithPath: "/Users/ken/Notes/plan.md")

}
