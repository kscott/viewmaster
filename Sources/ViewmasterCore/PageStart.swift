/// Where a page starts when it's shown.
public enum PageStart: Equatable, Sendable {
  case top

  /// Where he was reading, with the text at the size it had then. The same words are somewhere else at
  /// another size.
  case place(PagePosition, size: TextSize)

  /// A heading or footnote, or a PDF's `page=12`; the top when the page has none by that ID.
  case heading(id: String)

  // MARK: Lifecycle

  /// Where a link leads in its page: the heading it names, or the top.
  public init(heading: String?) {
    self = heading.map(Self.heading(id:)) ?? .top
  }
}
