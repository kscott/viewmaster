import Foundation

/// The system symbol the sidebar draws for an item: what kind of thing it is (FR-002).
///
/// This isn't `FileKind`, though they look alike: `FileKind` says how a file renders, and lumps
/// images and spreadsheets together as Quick Look's; the symbol says what the file is. Markdown and
/// code are the same sets in both, so those are read from there.
public enum SidebarSymbol {

  // MARK: Public

  /// A system symbol name; `doc`, a plain page, for a kind not on the list. Git's own gets a line
  /// with a branch, since a folder looks like something to click (Ken, 2026-12-30).
  public static func name(for item: FolderItem) -> String {
    guard !item.isGitFile else {
      return "arrow.triangle.pull"
    }

    guard !item.isFolder else {
      return "folder"
    }

    let ext = (item.name as NSString).pathExtension.lowercased()
    if FileKind.markdownExtensions.contains(ext) {
      return "doc.text"
    }

    if SourceLanguage.byExtension[ext] != nil {
      return "curlybraces"
    }

    return byExtension[ext] ?? "doc"
  }

  // MARK: Private

  private static let byExtension: [String: String] = symbols([
    "doc.plaintext": ["txt", "text", "log"],
    "tablecells": ["csv", "tsv", "xlsx", "xls", "numbers"],
    "photo": ["png", "jpg", "jpeg", "gif", "heic", "tif", "tiff", "webp", "bmp", "icns", "svg"],
    "doc.richtext": ["pdf", "doc", "docx", "rtf", "pages", "odt"],
    "curlybraces": ["html", "htm", "xhtml", "xml"],
    "doc.zipper": ["zip", "gz", "tgz", "tar", "bz2", "7z", "rar"],
    "play.rectangle": ["mov", "mp4", "m4v", "avi", "mkv"],
    "waveform": ["mp3", "m4a", "wav", "aiff", "aac", "flac"],
  ])

  /// Symbol → its extensions, turned around so each extension finds its symbol.
  private static func symbols(_ extensionsBySymbol: [String: [String]]) -> [String: String] {
    Dictionary(uniqueKeysWithValues: extensionsBySymbol.flatMap { symbol, extensions in
      extensions.map { ($0, symbol) }
    })
  }

}
