import Foundation

/// Wraps Apex's fragment in the complete themed page the web view loads (research R3, R5, R6).
public enum PageBuilder {

  // MARK: Public

  /// Nothing loads from the network; theme files and the folder's images load from disk.
  public static let contentSecurityPolicy = [
    "default-src 'none'",
    "img-src file: data:",
    "style-src file: 'unsafe-inline'",
    "script-src file: 'unsafe-inline'",
    "font-src file: data:",
  ].joined(separator: "; ")

  /// `folder` is where the note's relative links and images resolve from.
  public static func page(fragment: String, folder: URL, theme: ThemeFiles) -> RenderedPage {
    let html = """
      <!doctype html>
      <html>
      <head>
      <meta charset="utf-8">
      <meta http-equiv="Content-Security-Policy" content="\(contentSecurityPolicy)">
      <base href="\(attribute(folder.absoluteString))">
      \(stylesheet(theme.stylesheet))
      \(stylesheet(theme.lightSyntax, media: "(prefers-color-scheme: light)"))
      \(stylesheet(theme.darkSyntax, media: "(prefers-color-scheme: dark)"))
      \(stylesheet(theme.pageStylesheet))
      </head>
      <body class="normal">
      <div id="wrapper">\(fragment)</div>
      \(script(theme.highlighter))
      \(script(theme.pageScript))
      </body>
      </html>
      """

    return RenderedPage(html: html, fragment: fragment, folder: folder)
  }

  // MARK: Private

  private static func stylesheet(_ file: URL, media: String? = nil) -> String {
    let mediaAttribute = media.map { " media=\"\($0)\"" } ?? ""
    return "<link rel=\"stylesheet\" href=\"\(attribute(file.absoluteString))\"\(mediaAttribute)>"
  }

  private static func script(_ file: URL) -> String {
    "<script src=\"\(attribute(file.absoluteString))\"></script>"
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
