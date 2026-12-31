import Foundation
import Testing
@testable import ViewmasterCore

enum PageBuilderSpec {

  // MARK: Internal

  struct ContentPolicy {
    @Test
    func `the page carries its content policy`() throws {
      let pass = ScriptPass.pass(for: "<p>Seven</p>", of: URL(fileURLWithPath: "/notes/plan.md"))
      let html = try page(fragment: "<p>Seven</p>", file: URL(fileURLWithPath: "/notes/plan.md")).html

      #expect(html.contains("content=\"\(PageBuilder.contentSecurityPolicy(pass: pass))\""))
    }

    @Test
    func `images load from the web as well as from disk`() {
      #expect(PageBuilder.contentSecurityPolicy(pass: "secret").contains("img-src viewmaster-file: data: https: http:"))
    }

    @Test
    func `only scripts with the page's pass run`() {
      #expect(PageBuilder.contentSecurityPolicy(pass: "secret").contains("script-src 'nonce-secret';"))
    }
  }

  struct Folder {
    @Test
    func `relative links and images resolve from the note's folder`() throws {
      let html = try page(file: URL(fileURLWithPath: "/notes/My Projects/plan.md")).html

      #expect(html.contains("<base href=\"viewmaster-file:///notes/My%20Projects/\">"))
    }
  }

  struct Body {
    @Test
    func `Apex's fragment sits inside Marked's wrapper`() throws {
      #expect(try page(fragment: "<h1>Reel</h1>").html.contains("<div id=\"wrapper\"><h1>Reel</h1></div>"))
    }

    @Test
    func `the fragment is kept for updating the page in place`() throws {
      #expect(try page(fragment: "<p>Seven</p>").fragment == "<p>Seven</p>")
    }

    @Test
    func `the page starts in Marked's light appearance`() throws {
      #expect(try page().html.contains("<body class=\"normal\">"))
    }
  }

  struct Scripts {
    @Test(arguments: ["highlight.min.js", "page.js", "viewmaster.js", "find.js"])
    func `each of the page's scripts is loaded`(name: String) throws {
      #expect(try page().html.contains("/\(name)\"></script>"))
    }
  }

  struct Theme {
    @Test
    func `dark code colors apply only in dark mode`() throws {
      let html = try page().html

      #expect(html.contains("syntax-github-dark.css\" media=\"(prefers-color-scheme: dark)\""))
    }

    @Test
    func `the theme loads through the app, wherever the app is`() throws {
      #expect(try page().html.contains("<link rel=\"stylesheet\" href=\"viewmaster-file:///"))
    }

    @Test
    func `a quote in a file location can't break out of its attribute`() throws {
      let folder = try TemporaryFolder()
      let odd = try folder.folder("say \"hi\"")

      for name in [
        "github.css",
        "syntax-github.css",
        "syntax-github-dark.css",
        "viewmaster.css",
        "find.css",
        "tint.css",
        "highlight.min.js",
        "page.js",
        "viewmaster.js",
        "find.js",
        "color-worker.js",
      ] {
        try folder.file("say \"hi\"/\(name)")
      }

      let theme = try ThemeFiles(theme: .github, directory: odd)

      let note = odd.appendingPathComponent("plan.md")
      let page = PageBuilder.page(fragment: "", file: note, id: PageID(item: note, form: .page), theme: theme)

      #expect(!page.html.contains("say \"hi\""))
    }
  }

  // MARK: Private

  private static func page(
    fragment: String = "<p>Body</p>",
    file: URL = URL(fileURLWithPath: "/notes/plan.md"),
  ) throws -> RenderedPage {
    let resources = Bundle.module.bundleURL.deletingLastPathComponent()
    let theme = try ThemeFiles(theme: .github, resources: resources)
    return PageBuilder.page(fragment: fragment, file: file, id: PageID(item: file, form: .page), theme: theme)
  }

}
