import Testing
@testable import ViewmasterCore

@Suite("MarkdownRenderer")
struct MarkdownRendererSpec {
    @Suite("Headings")
    struct Headings {
        @Test("a top-level heading becomes an h1")
        func h1() {
            #expect(MarkdownRenderer.html(from: "# Viewmaster").contains("<h1"))
        }
    }

    @Suite("Task lists")
    struct TaskLists {
        @Test("an unchecked task item renders a checkbox")
        func unchecked() {
            #expect(MarkdownRenderer.html(from: "- [ ] buy film").contains("type=\"checkbox\""))
        }
    }

    @Suite("Tables")
    struct Tables {
        @Test("a pipe table renders a table element")
        func table() {
            let markdown = """
            | Title | Year |
            |---|---|
            | Heat | 1995 |
            """
            #expect(MarkdownRenderer.html(from: markdown).contains("<table"))
        }
    }

    @Suite("Empty input")
    struct Empty {
        @Test("an empty document renders no elements")
        func empty() {
            #expect(!MarkdownRenderer.html(from: "").contains("<"))
        }
    }
}
