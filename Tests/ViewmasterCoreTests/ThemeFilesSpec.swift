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
        files.highlighter,
        files.pageScript,
        files.findScript,
      ]

      #expect(all.allSatisfy { FileManager.default.fileExists(atPath: $0.path) })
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
