import Testing
@testable import ViewmasterCore

enum SourceFragmentSpec {

  // MARK: Internal

  struct Code {
    @Test
    func `code names its language for the highlighter`() {
      #expect(html("let a = 1", SourceLanguage("swift")).contains("lang=\"swift\""))
    }

    @Test
    func `code carries the limits on coloring it`() {
      #expect(html("a", .shell).contains("data-color-now=\"100000\" data-color-time=\"5.0\" data-piece-time=\"0.0000030\""))
    }

    @Test
    func `code doesn't wrap`() {
      #expect(html("a", .shell).hasPrefix("<pre class=\"viewmaster-source\" "))
    }

    @Test
    func `markup in a file is shown, not run`() {
      #expect(html("<script>alert(1)</script>", .svg).contains("<code>&lt;script&gt;alert(1)&lt;/script&gt;</code>"))
    }
  }

  struct PlainText {
    @Test
    func `plain text wraps and isn't colored`() {
      #expect(html("a & b", nil) == "<pre class=\"viewmaster-source viewmaster-wraps\"><code>a &amp; b</code></pre>")
    }
  }

  struct Notes {
    @Test
    func `a note's source is colored and wraps`() {
      #expect(html("# Plan", .markdown).hasPrefix("<pre class=\"viewmaster-source viewmaster-wraps\" lang=\"markdown\""))
    }
  }

  // MARK: Private

  private static func html(_ text: String, _ language: SourceLanguage?) -> String {
    SourceFragment.html(from: text, language: language, limits: .standard)
  }

}
