import Foundation

/// Decides what clicking a link in a note does (spec 006, FR-001 to FR-007).
public enum LinkTarget: Equatable, Sendable {
  /// Go to this heading or footnote in the page showing.
  case heading(id: String)

  /// Go to the top of the page showing.
  case top

  /// Show this item of the opened folder in the same window; nil is the opened folder itself.
  case show(item: URL?, heading: String?)

  /// Open a window on `folder`, with `selection` showing or the folder's own page.
  case newWindow(folder: URL, selection: URL?, heading: String?)

  /// Hand it to the Mac to open: a web or mail link, or a file for its own app.
  case openInApp(URL)

  /// Opening it would run it, so Finder shows it instead.
  case showInFinder(URL)

  case missing(URL)

  // MARK: Lifecycle

  /// `link` is the address the page gave, `page` the file it shows and `root` the opened folder.
  public init(link: URL, page: URL, root: URL, reader: FolderReader) {
    guard let file = Self.file(at: link) else {
      self = .openInApp(link)
      return
    }

    let heading = Self.heading(in: file)

    // `#id` resolves against the page's base, which is the note's folder.
    if file.fragment != nil, FolderTree.key(file) == FolderTree.key(page.deletingLastPathComponent()) {
      self = heading.map(Self.heading(id:)) ?? .top
      return
    }

    let paths = Self.paths(of: file)
    guard let facts = paths.lazy.compactMap(reader.facts(at:)).first else {
      self = .missing(paths[0])
      return
    }

    switch facts.kind {
    case .runnable:
      self = .showInFinder(facts.url)
    case .other:
      self = .openInApp(facts.url)
    case .note,
         .folder:
      self = Self.shown(facts, heading: heading, page: page, root: root, reader: reader)
    }
  }

  // MARK: Internal

  /// The file a link names; nil when it isn't to a file.
  static func file(at link: URL) -> URL? {
    PageAddress.file(at: link) ?? (link.isFileURL ? link : nil)
  }

  /// The heading a link names, as the page spells its ID.
  static func heading(in link: URL) -> String? {
    let id = link.fragment(percentEncoded: false)
    return id?.isEmpty == false ? id : nil
  }

  // MARK: Private

  /// Where the file could be: its path, or with a `?` its path with everything after that, for a name
  /// that has one.
  private static func paths(of file: URL) -> [URL] {
    let path = file.path
    let query = file.query(percentEncoded: false)
    return [path, query.map { "\(path)?\($0)" }].compactMap(\.self).map { URL(fileURLWithPath: $0) }
  }

  private static func shown(
    _ facts: FileFacts,
    heading: String?,
    page: URL,
    root: URL,
    reader: FolderReader,
  ) -> LinkTarget {
    guard let names = reader.names(from: root, to: facts.url) else {
      return newWindow(facts, heading: heading)
    }

    // Built down from the opened folder, as the sidebar's items are, so it's the same URL as the row's.
    let item = names.reduce(root) { $0.appendingPathComponent($1) }

    if FolderTree.key(item) == FolderTree.key(page) {
      return heading.map(Self.heading(id:)) ?? .top
    }

    return .show(item: names.isEmpty ? nil : item, heading: heading)
  }

  private static func newWindow(_ facts: FileFacts, heading: String?) -> LinkTarget {
    if facts.kind == .folder {
      .newWindow(folder: facts.url, selection: nil, heading: heading)
    } else {
      .newWindow(folder: facts.url.deletingLastPathComponent(), selection: facts.url, heading: heading)
    }
  }
}
