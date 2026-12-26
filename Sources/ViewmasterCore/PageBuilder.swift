import Foundation

/// Wraps Apex's fragment in the complete themed page the web view loads (research R3, R5, R6).
public enum PageBuilder {

  // MARK: Public

  /// Images load as the note has them, from disk or the web; styles, scripts and fonts come
  /// only from the theme's own files. Files on disk come through the app (`PageAddress`).
  public static let contentSecurityPolicy = [
    "default-src 'none'",
    "img-src \(PageAddress.scheme): data: https: http:",
    "style-src \(PageAddress.scheme): 'unsafe-inline'",
    "script-src \(PageAddress.scheme): 'unsafe-inline'",
    "font-src \(PageAddress.scheme): data:",
  ].joined(separator: "; ")

  /// `file` is the note; its relative links and images resolve from the folder that holds it.
  public static func page(fragment: String, file: URL, theme: ThemeFiles) -> RenderedPage {
    let folder = file.deletingLastPathComponent()
    let html = """
      <!doctype html>
      <html>
      <head>
      <meta charset="utf-8">
      <meta http-equiv="Content-Security-Policy" content="\(contentSecurityPolicy)">
      <base href="\(attribute(PageAddress.address(of: folder).absoluteString))">
      \(stylesheet(theme.stylesheet))
      \(stylesheet(theme.lightSyntax, media: "(prefers-color-scheme: light)"))
      \(stylesheet(theme.darkSyntax, media: "(prefers-color-scheme: dark)"))
      \(stylesheet(theme.pageStylesheet))
      </head>
      <body class="normal">
      <div id="wrapper">\(fragment)</div>
      \(script(theme.highlighter))
      \(script(theme.pageScript))
      \(script(theme.findScript))
      </body>
      </html>
      """

    return RenderedPage(html: html, fragment: fragment, file: file)
  }

  // MARK: Private

  private static func stylesheet(_ file: URL, media: String? = nil) -> String {
    let mediaAttribute = media.map { " media=\"\($0)\"" } ?? ""
    return "<link rel=\"stylesheet\" href=\"\(attribute(PageAddress.address(of: file).absoluteString))\"\(mediaAttribute)>"
  }

  private static func script(_ file: URL) -> String {
    "<script src=\"\(attribute(PageAddress.address(of: file).absoluteString))\"></script>"
  }

  /// Safe inside a double-quoted HTML attribute.
  private static func attribute(_ value: String) -> String {
    value
      .replacing("&", with: "&amp;")
      .replacing("\"", with: "&quot;")
      .replacing("<", with: "&lt;")
      .replacing(">", with: "&gt;")
  }

}
