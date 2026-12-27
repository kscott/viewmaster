import Foundation

/// Finds a theme's files, and the page's own script and styles, in the directory the app passes in.
public struct ThemeFiles: Equatable, Sendable {

  // MARK: Lifecycle

  /// Fails naming the first file that isn't there, so a broken install says so (constitution V).
  public init(theme: Theme, directory: URL) throws(PaneProblem) {
    func locate(_ name: String) throws(PaneProblem) -> URL {
      let file = directory.appendingPathComponent(name)
      guard FileManager.default.fileExists(atPath: file.path) else {
        throw PaneProblem(itemName: name, kind: .themeMissing)
      }

      return file
    }

    stylesheet = try locate(theme.stylesheet)
    lightSyntax = try locate(theme.lightSyntax)
    darkSyntax = try locate(theme.darkSyntax)
    pageStylesheet = try locate(Self.pageStylesheetName)
    highlighter = try locate(Self.highlighterName)
    pageScript = try locate(Self.pageScriptName)
    findScript = try locate(Self.findScriptName)
    colorScript = try locate(Self.colorScriptName)
  }

  /// The theme inside Core's resource bundle, found in `resources`: the app's
  /// `Contents/Resources`, or the build folder under `swift run` (research R4).
  public init(theme: Theme, resources: URL) throws(PaneProblem) {
    let bundleURL = resources.appendingPathComponent(Self.resourceBundleName)
    guard let directory = Bundle(url: bundleURL)?.resourceURL?.appendingPathComponent("Theme") else {
      throw PaneProblem(itemName: Self.resourceBundleName, kind: .themeMissing)
    }

    try self.init(theme: theme, directory: directory)
  }

  // MARK: Public

  public let stylesheet: URL
  public let lightSyntax: URL
  public let darkSyntax: URL

  /// Viewmaster's own layer: page padding and the broken-image icon.
  public let pageStylesheet: URL

  /// Highlight.js.
  public let highlighter: URL

  /// Viewmaster's own script: appearance, highlighting, broken images, in-place updates.
  public let pageScript: URL

  /// Viewmaster's own script for Find: looks for a pattern in the page and marks what it finds.
  public let findScript: URL

  /// Colors a long file beside the page. The page's script loads it, from the folder they share.
  public let colorScript: URL

  // MARK: Internal

  static let resourceBundleName = "Viewmaster_ViewmasterCore.bundle"
  static let pageStylesheetName = "viewmaster.css"
  static let highlighterName = "highlight.min.js"
  static let pageScriptName = "viewmaster.js"
  static let findScriptName = "find.js"
  static let colorScriptName = "color-worker.js"

}
