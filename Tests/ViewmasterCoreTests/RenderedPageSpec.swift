import Foundation
import Testing
@testable import ViewmasterCore

enum RenderedPageSpec {

  // MARK: Internal

  struct Changes {
    @Test
    func `the first page is loaded`() {
      #expect(page("/notes/a.md").change(from: nil) == .load)
    }

    @Test
    func `another document is loaded though it's made of the same`() {
      #expect(page("/notes/a.md").change(from: page("/notes/b.md")) == .load)
    }

    @Test
    func `the same document only changes as its contents did`() {
      #expect(page("/notes/a.md").change(from: page("/notes/a.md")) == .none)
    }
  }

  // MARK: Private

  private static func page(_ path: String) -> RenderedPage {
    let file = URL(fileURLWithPath: path)
    return RenderedPage(id: PageID(item: file, form: .page), contents: .built(html: "", fragment: ""), file: file)
  }

}
