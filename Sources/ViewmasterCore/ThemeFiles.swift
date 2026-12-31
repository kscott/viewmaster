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
    findStylesheet = try locate(Self.findStylesheetName)
    tintStylesheet = try locate(Self.tintStylesheetName)
    highlighter = try locate(Self.highlighterName)
    pageScript = try locate(Self.pageScriptName)
    builtPageScript = try locate(Self.builtPageScriptName)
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

  /// The colors of what Find found, on any page.
  public let findStylesheet: URL

  /// What's behind an HTML file with no background of its own, in dark mode.
  public let tintStylesheet: URL

  /// Highlight.js.
  public let highlighter: URL

  /// Viewmaster's own script for any page, an HTML file too: the place, the links, what he clicks.
  public let pageScript: URL

  /// The rest of it, for the pages Viewmaster writes: appearance, highlighting, broken images, in-place
  /// updates.
  public let builtPageScript: URL

  /// Viewmaster's own script for Find: looks for a pattern in the page and marks what it finds.
  public let findScript: URL

  /// Colors a long file beside the page. The page's script loads it, from the folder they share.
  public let colorScript: URL

  // MARK: Internal

  static let resourceBundleName = "Viewmaster_ViewmasterCore.bundle"
  static let pageStylesheetName = "viewmaster.css"
  static let findStylesheetName = "find.css"
  static let tintStylesheetName = "tint.css"
  static let highlighterName = "highlight.min.js"
  static let pageScriptName = "page.js"
  static let builtPageScriptName = "viewmaster.js"
  static let findScriptName = "find.js"
  static let colorScriptName = "color-worker.js"

}
