import Foundation
import Testing
@testable import ViewmasterCore

enum ThemeFilesSpec {
  struct Bundled {
    @Test
    func `the bundled GitHub theme is found beside Core's resource bundle`() throws {
      let resources = Bundle.module.bundleURL.deletingLastPathComponent()

      let files = try ThemeFiles(theme: .github, resources: resources)

      #expect(files.stylesheet.lastPathComponent == "github.css")
    }

    @Test
    func `every bundled theme file is on disk`() throws {
      let resources = Bundle.module.bundleURL.deletingLastPathComponent()
      let files = try ThemeFiles(theme: .github, resources: resources)
      let all = [
        files.stylesheet,
        files.lightSyntax,
        files.darkSyntax,
        files.pageStylesheet,
        files.findStylesheet,
        files.tintStylesheet,
        files.highlighter,
        files.pageScript,
        files.builtPageScript,
        files.findScript,
        files.colorScript,
      ]

      #expect(all.allSatisfy { FileManager.default.fileExists(atPath: $0.path) })
    }

    /// Text size changes the page's base size, so text with a fixed size of its own would stay
    /// behind (spec 005).
    @Test
    func `on screen, no stylesheet gives text a fixed size`() throws {
      let resources = Bundle.module.bundleURL.deletingLastPathComponent()
      let files = try ThemeFiles(theme: .github, resources: resources)
      let printRules = /@media print\s*\{(?:[^{}]*\{[^{}]*\})*[^{}]*\}/
      let fixedSize = /font(?:-size)?\s*:[^;}]*\d(?:px|pt)/

      let onScreen = try [files.stylesheet, files.lightSyntax, files.darkSyntax, files.pageStylesheet]
        .map { try String(contentsOf: $0, encoding: .utf8).replacing(printRules, with: "") }

      #expect(onScreen.flatMap { $0.matches(of: fixedSize).map { String($0.output) } } == [])
    }

    /// Ken, 2026-12-30: an HTML file's tint is the one behind pictures, which lets some of the dark page
    /// through.
    @Test
    func `the tint is what a picture's backing comes out as on the dark page`() throws {
      let resources = Bundle.module.bundleURL.deletingLastPathComponent()
      let files = try ThemeFiles(theme: .github, resources: resources)
      let backing = try #require(
        String(contentsOf: files.pageStylesheet, encoding: .utf8)
          .firstMatch(of: /\.inverted \.viewmaster-picture \{\s*background-color: rgba\((\d+), (\d+), (\d+), ([\d.]+)\)/)
      )

      let tint = try #require(String(contentsOf: files.tintStylesheet, encoding: .utf8).firstMatch(of: /#([0-9a-f]{6})/))

      let share = try #require(Double(backing.4))
      let page = Theme.github.page.dark
      let mixed = [(backing.1, page.red), (backing.2, page.green), (backing.3, page.blue)].map { over, under in
        Int(((Double(over) ?? 0) * share + under * 255 * (1 - share)).rounded())
      }

      #expect(String(tint.1) == mixed.map { String(format: "%02x", $0) }.joined())
    }

    /// Ken, 2026-12-26: "the border is annoying in this context" (#103). The theme's own border is
    /// `!important`, so only another `!important` removes it.
    @Test
    func `the page has no box around it`() throws {
      let resources = Bundle.module.bundleURL.deletingLastPathComponent()
      let files = try ThemeFiles(theme: .github, resources: resources)
      let pageStyles = try String(contentsOf: files.pageStylesheet, encoding: .utf8)

      #expect(pageStyles.contains(/\n#wrapper \{[^}]*border: none !important;/))
    }
  }

  struct Missing {
    @Test
    func `a missing resource bundle is named`() throws {
      let folder = try TemporaryFolder()

      #expect(throws: PaneProblem(itemName: "Viewmaster_ViewmasterCore.bundle", kind: .themeMissing)) {
        try ThemeFiles(theme: .github, resources: folder.url)
      }
    }

    @Test
    func `a missing theme file is named`() throws {
      let folder = try TemporaryFolder()
      for name in ["github.css", "syntax-github.css", "viewmaster.css", "highlight.min.js", "viewmaster.js", "find.js"] {
        try folder.file(name)
      }

      #expect(throws: PaneProblem(itemName: "syntax-github-dark.css", kind: .themeMissing)) {
        try ThemeFiles(theme: .github, directory: folder.url)
      }
    }
  }
}
