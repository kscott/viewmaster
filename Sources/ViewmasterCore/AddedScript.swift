import Foundation

/// The script Viewmaster adds to an HTML file, which the app runs where the page can't see it: `page.js` and
/// `find.js`, started with their styles (spec 011, contracts/page-script.md).
enum AddedScript {

  // MARK: Internal

  /// It runs in the page's frames as well, where only `page.js` has something to do.
  static func source(theme: ThemeFiles, reader: FolderReader) throws(FolderReadError) -> String {
    let page = try reader.text(of: theme.pageScript)
    let find = try reader.text(of: theme.findScript)
    let findStyles = try literal(reader.text(of: theme.findStylesheet))
    let tintStyles = try literal(reader.text(of: theme.tintStylesheet))

    return """
      \(page)
      if (window === window.top) {
      \(find)
      viewmaster.begin(\(findStyles), \(tintStyles));
      viewmasterFind.watch();
      }
      """
  }

  // MARK: Private

  /// `text` as JavaScript writes it. In a template, only these mean anything.
  private static func literal(_ text: String) -> String {
    let escaped = text
      .replacing("\\", with: "\\\\")
      .replacing("`", with: "\\`")
      .replacing("${", with: "\\${")

    return "`\(escaped)`"
  }

}
