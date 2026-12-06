import Apex
import Foundation

/// Marked's Apex settings, as one value that builds the C options for a render (research R1, R2).
public struct RenderSettings: Equatable, Sendable {

  // MARK: Public

  /// What Marked 3 does: unified mode with header IDs, raw HTML, includes from the note's
  /// folder, and front matter left out of the page. One deliberate difference: `~` and `^`
  /// stay literal, because Apex's sub/superscript turns `~600` and `^J` into markup and its
  /// escape is broken (ApexMarkdown/apex#35).
  public static let marked = RenderSettings(
    isGitHubFlavored: false,
    generatesHeaderIDs: true,
    allowsRawHTML: true,
    includesFiles: true,
    stripsFrontMatter: true,
    marksSuperscriptAndSubscript: false,
  )

  /// Release notes (spec 002): GitHub Flavored Markdown, the dialect the same notes are shown in
  /// on the GitHub Release, so the update dialog matches it. Unified mode would also read a first
  /// line like `Key: value` as metadata and drop it. Nothing is pulled in from other files.
  public static let releaseNotes = RenderSettings(
    isGitHubFlavored: true,
    generatesHeaderIDs: true,
    allowsRawHTML: true,
    includesFiles: false,
    stripsFrontMatter: false,
    marksSuperscriptAndSubscript: false,
  )

  /// GitHub Flavored Markdown instead of Apex's unified mode, which Marked uses.
  public let isGitHubFlavored: Bool
  public let generatesHeaderIDs: Bool
  public let allowsRawHTML: Bool
  public let includesFiles: Bool
  public let stripsFrontMatter: Bool
  public let marksSuperscriptAndSubscript: Bool

  // MARK: Internal

  /// Builds the options for one render, with `folder` as the base for includes and images.
  /// The folder's C string only lives for the call, so the options never leave `body`.
  func withOptions<Result>(folder: URL, _ body: (inout apex_options) -> Result) -> Result {
    folder.path.withCString { folderPath in
      var options = apex_options_for_mode(isGitHubFlavored ? APEX_MODE_GFM : APEX_MODE_UNIFIED)
      options.generate_header_ids = generatesHeaderIDs
      options.unsafe = allowsRawHTML
      options.enable_file_includes = includesFiles
      options.strip_metadata = stripsFrontMatter
      options.enable_sup_sub = marksSuperscriptAndSubscript
      options.base_directory = folderPath
      Self.keepLocal(&options)
      return body(&options)
    }
  }

  // MARK: Private

  /// Rendering a note never runs another program or fetches Apex plugins. Not a setting:
  /// these are off for every render.
  private static func keepLocal(_ options: inout apex_options) {
    options.enable_plugins = false
    options.allow_external_plugin_detection = false
    options.code_highlighter = nil
  }

}
