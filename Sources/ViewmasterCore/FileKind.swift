import Foundation

/// How Viewmaster displays a file, decided from its name alone (docs/spec.md, Requirements).
public enum FileKind: Equatable, Hashable, Sendable {
  /// Rendered with Apex in the Marked theme.
  case markdown

  /// Rendered as a table.
  case delimited(Delimiter)

  /// Shown as highlighted source.
  case source(SourceLanguage)

  /// Shown as it is, long lines wrapped.
  case plainText

  /// Shown as a picture.
  case picture(PictureFormat)

  /// An HTML file, shown as the page it makes (spec 011).
  case webPage

  /// No extension, and no name that says: its first line decides, once it's opened (spec 007, FR-005).
  case undetermined

  /// Shown in the Mac's PDF viewer.
  case pdf

  /// Handed to Quick Look.
  case other

  // MARK: Lifecycle

  public init(fileName: String) {
    let name = fileName.lowercased()
    let ext = (name as NSString).pathExtension

    if let language = SourceLanguage.byName[name] ?? SourceLanguage.byExtension[ext] {
      self = .source(language)
    } else if let kind = Self.byExtension[ext] {
      self = kind
    } else if Self.plainTextNames.contains(name) {
      self = .plainText
    } else {
      self = ext.isEmpty ? .undetermined : .other
    }
  }

  // MARK: Public

  public enum Delimiter: Equatable, Hashable, Sendable {
    case comma
    case tab
  }

  // MARK: Internal

  static let markdownExtensions: Set = ["md", "markdown", "mdown", "mkd", "mmd"]

  /// Whether Viewmaster shows it itself, on a page.
  var isShown: Bool {
    isText || self == .picture(.bitmap) || self == .webPage
  }

  /// Whether its page is made from its text.
  var isText: Bool {
    switch self {
    case .markdown,
         .delimited,
         .source,
         .plainText,
         .picture(.svg),
         .undetermined: true
    case .picture(.bitmap),
         .webPage,
         .pdf,
         .other: false
    }
  }

  // MARK: Private

  private static let plainTextExtensions = ["txt", "text", "log", "lock", "rst", "srt", "vtt"]
  private static let bitmapExtensions = ["png", "jpg", "jpeg", "heic", "gif", "tif", "tiff", "webp", "bmp", "icns"]

  private static let byExtension: [String: FileKind] = [
    "csv": .delimited(.comma),
    "tsv": .delimited(.tab),
    "pdf": .pdf,
    "svg": .picture(.svg),
    "html": .webPage,
    "htm": .webPage,
    "xhtml": .webPage, // Kept strict by WebKit, which goes by the extension.
  ]
  .merging(
    markdownExtensions.map { ($0, .markdown) }
      + plainTextExtensions.map { ($0, .plainText) }
      + bitmapExtensions.map { ($0, .picture(.bitmap)) }
  ) { $1 }

  private static let plainTextNames: Set = [
    "authors",
    "changelog",
    "changes",
    "codeowners",
    "contributors",
    "copying",
    "copyright",
    "install",
    "licence",
    "license",
    "news",
    "notice",
    "readme",
    "todo",
    "version",
  ]
}
