import Foundation

/// Wraps a fragment, Apex's or a text file's, in the complete themed page the web view loads (research R3, R5, R6).
public enum PageBuilder {

  // MARK: Public

  /// `file` is what the fragment was made from; its relative links and images resolve from the folder
  /// that holds it. `id` is the document it's shown as.
  public static func page(fragment: String, file: URL, id: PageID, theme: ThemeFiles) -> RenderedPage {
    let folder = file.deletingLastPathComponent()
    let pass = ScriptPass.pass(for: fragment, of: file)
    let html = """
      <!doctype html>
      <html>
      <head>
      <meta charset="utf-8">
      <meta http-equiv="Content-Security-Policy" content="\(contentSecurityPolicy(pass: pass))">
      <base href="\(HTMLText.escaped(PageAddress.address(of: folder).absoluteString))">
      \(stylesheet(theme.stylesheet))
      \(stylesheet(theme.lightSyntax, media: "(prefers-color-scheme: light)"))
      \(stylesheet(theme.darkSyntax, media: "(prefers-color-scheme: dark)"))
      \(stylesheet(theme.pageStylesheet))
      \(stylesheet(theme.findStylesheet))
      </head>
      <body class="normal">
      <div id="wrapper">\(fragment)</div>
      \(script(theme.highlighter, pass: pass))
      \(script(theme.pageScript, pass: pass))
      \(script(theme.builtPageScript, pass: pass))
      \(script(theme.findScript, pass: pass))
      </body>
      </html>
      """

    return RenderedPage(id: id, contents: .built(html: html, fragment: fragment), file: file)
  }

  // MARK: Internal

  /// Images load as the note has them, from disk or the web; styles and fonts come only from the theme's own
  /// files, and only scripts with `pass` run. Files on disk come through the app (`PageAddress`).
  static func contentSecurityPolicy(pass: String) -> String {
    [
      "default-src 'none'",
      "img-src \(PageAddress.scheme): data: https: http:",
      "style-src \(PageAddress.scheme): 'unsafe-inline'",
      "script-src 'nonce-\(pass)'",
      "worker-src \(PageAddress.scheme):",
      "font-src \(PageAddress.scheme): data:",
    ].joined(separator: "; ")
  }

  // MARK: Private

  private static func stylesheet(_ file: URL, media: String? = nil) -> String {
    let mediaAttribute = media.map { " media=\"\($0)\"" } ?? ""
    return "<link rel=\"stylesheet\" href=\"\(HTMLText.escaped(PageAddress.address(of: file).absoluteString))\"\(mediaAttribute)>"
  }

  private static func script(_ file: URL, pass: String) -> String {
    "<script nonce=\"\(pass)\" src=\"\(HTMLText.escaped(PageAddress.address(of: file).absoluteString))\"></script>"
  }

}
