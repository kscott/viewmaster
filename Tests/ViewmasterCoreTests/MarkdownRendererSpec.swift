import Foundation
import Testing
@testable import ViewmasterCore

enum MarkdownRendererSpec {

  // MARK: Internal

  struct Headings {
    @Test
    func `a top-level heading becomes an h1`() {
      #expect(rendered("# Viewmaster").contains("<h1"))
    }

    @Test
    func `a heading gets an ID for links to it`() {
      #expect(rendered("# Reading list").contains("id=\"reading-list\""))
    }
  }

  struct Cancelled {
    @Test
    func `a note nobody's waiting for anymore isn't rendered`() async {
      let task = Task {
        withUnsafeCurrentTask { $0?.cancel() }
        return MarkdownRendererSpec.rendered("# Plan")
      }

      #expect(await task.value == "")
    }
  }

  struct TaskLists {
    @Test
    func `an unchecked task item renders a checkbox`() {
      #expect(rendered("- [ ] buy film").contains("type=\"checkbox\""))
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

      #expect(rendered(markdown).contains("<table"))
    }
  }

  struct Footnotes {
    @Test
    func `a footnote renders a link to its note`() {
      #expect(rendered("Film.[^1]\n\n[^1]: Kodak Portra.").contains("href=\"#fn"))
    }
  }

  struct CodeFences {
    @Test
    func `a fenced code block carries its language for highlighting`() {
      #expect(rendered("```swift\nlet reel = 7\n```").contains("<pre lang=\"swift\">"))
    }
  }

  struct LiteralMarks {
    @Test
    func `a tilde before a number stays a tilde`() {
      #expect(rendered("About ~600+ entries.").contains("~600+"))
    }

    @Test
    func `a caret in key notation stays a caret`() {
      #expect(rendered("Press J^J to join.").contains("J^J"))
    }
  }

  struct RawHTML {
    @Test
    func `HTML in a note goes into the page as written`() {
      #expect(rendered("<details><summary>More</summary>Reel 7</details>").contains("<details><summary>More</summary>"))
    }
  }

  struct FrontMatter {
    @Test
    func `YAML front matter doesn't appear in the page`() {
      #expect(!rendered("---\ntitle: Secret\n---\n\n# Body").contains("Secret"))
    }
  }

  struct Includes {
    @Test
    func `an include is read from the note's own folder`() throws {
      let folder = try TemporaryFolder()
      try folder.file("part.md", "Included paragraph.")
      let source = MarkdownSource(text: "<<[part.md]", folder: folder.url)

      #expect(MarkdownRenderer.html(from: source).contains("Included paragraph."))
    }
  }

  struct EmptyInput {
    @Test
    func `an empty document renders no elements`() {
      #expect(!rendered("").contains("<"))
    }
  }

  // MARK: Private

  private static func rendered(_ markdown: String) -> String {
    MarkdownRenderer.html(from: MarkdownSource(text: markdown, folder: URL(fileURLWithPath: "/notes")))
  }

}
