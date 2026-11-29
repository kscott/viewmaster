import Testing
@testable import ViewmasterCore

enum MarkdownRendererSpec {
  struct Headings {
    @Test
    func `a top-level heading becomes an h1`() {
      #expect(MarkdownRenderer.html(from: "# Viewmaster").contains("<h1"))
    }
  }

  struct TaskLists {
    @Test
    func `an unchecked task item renders a checkbox`() {
      #expect(MarkdownRenderer.html(from: "- [ ] buy film").contains("type=\"checkbox\""))
    }
  }

  struct Tables {
    @Test
    func `a pipe table renders a table element`() {
      let markdown = """
        | Title | Year |
        |---|---|
        | Heat | 1995 |
        """

      #expect(MarkdownRenderer.html(from: markdown).contains("<table"))
    }
  }

  struct EmptyInput {
    @Test
    func `an empty document renders no elements`() {
      #expect(!MarkdownRenderer.html(from: "").contains("<"))
    }
  }
}
