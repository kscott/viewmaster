import Foundation
import JavaScriptCore
import Testing
@testable import ViewmasterCore

enum AddedScriptSpec {

  // MARK: Internal

  struct Source {
    @Test
    func `the bundled scripts make one that can be run`() throws {
      let theme = try ThemeFiles(theme: .github, resources: Bundle.module.bundleURL.deletingLastPathComponent())
      let source = try AddedScript.source(theme: theme, reader: FolderReader())

      #expect(JSCheckScriptSyntax(JSGlobalContextCreate(nil), JSStringCreateWithUTF8CString(source), nil, 0, nil))
    }

    @Test
    func `styles reach the page as they're written`() throws {
      let styles = "a::after { content: \"`${1}\\201C\"; }"
      let context = try #require(JSContext())
      context.evaluateScript("var window = { top: null }, given = null; window.top = window;")

      context
        .evaluateScript(
          "var viewmaster = { begin: function (find) { given = find; } }, viewmasterFind = { watch: function () { } };"
        )

      try context.evaluateScript(source(findStyles: styles))

      #expect(context.objectForKeyedSubscript("given").toString() == styles)
    }
  }

  struct Missing {
    @Test
    func `a script that can't be read is named`() throws {
      let folder = try themeFolder()
      let theme = try ThemeFiles(theme: .github, directory: folder.url)
      try FileManager.default.removeItem(at: theme.findScript)

      #expect(throws: FolderReadError(itemName: "find.js", cause: .missing)) {
        try AddedScript.source(theme: theme, reader: FolderReader())
      }
    }
  }

  // MARK: Private

  private static func source(findStyles: String) throws -> String {
    let folder = try themeFolder()
    try folder.file("find.css", findStyles)
    return try AddedScript.source(theme: ThemeFiles(theme: .github, directory: folder.url), reader: FolderReader())
  }

  /// A theme whose files are all there, and empty.
  private static func themeFolder() throws -> TemporaryFolder {
    let folder = try TemporaryFolder()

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
      try folder.file(name)
    }

    return folder
  }

}
