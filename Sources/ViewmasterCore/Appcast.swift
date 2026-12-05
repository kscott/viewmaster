import Foundation

// MARK: - Appcast

/// The update feed Sparkle reads: one channel holding the newest release, in Sparkle's RSS format.
public struct Appcast: Equatable, Sendable {

  // MARK: Lifecycle

  public init(item: AppcastItem) {
    self.item = item
  }

  // MARK: Public

  public let item: AppcastItem

  public var xml: String {
    let version = Self.escaped(item.version.description)
    return """
      <?xml version="1.0" encoding="utf-8"?>
      <rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
        <channel>
          <title>Viewmaster</title>
          <item>
            <title>Viewmaster \(version)</title>
            <pubDate>\(Self.rfc822(item.publishedAt))</pubDate>
            <sparkle:version>\(version)</sparkle:version>
            <sparkle:shortVersionString>\(version)</sparkle:shortVersionString>
            <sparkle:minimumSystemVersion>\(Self.escaped(item.minimumSystemVersion))</sparkle:minimumSystemVersion>
            <description><![CDATA[\(Self.cdataSafe(item.notes.html))]]></description>
            <enclosure url="\(Self.escaped(item.downloadURL.absoluteString))" length="\(item.length)" \
      type="application/octet-stream" sparkle:edSignature="\(Self.escaped(item.signature))"/>
          </item>
        </channel>
      </rss>

      """
  }

  /// Whether a fetched feed lists `version` with `downloadURL` as its download (FR-010).
  public static func lists(_ version: AppVersion, downloadURL: URL, in feed: Data) -> FeedCheck {
    let reader = FeedReader()
    let parser = XMLParser(data: feed)
    parser.delegate = reader

    guard parser.parse(), reader.isRSS else {
      return .unreadable
    }

    let isListed = reader.items.contains { item in
      item.version == version.description && item.url == downloadURL.absoluteString
    }

    return isListed ? .listed : .missing(found: reader.items.compactMap(\.version))
  }

  // MARK: Private

  /// XML's five special characters, as entities.
  private static func escaped(_ text: String) -> String {
    text
      .replacing("&", with: "&amp;")
      .replacing("<", with: "&lt;")
      .replacing(">", with: "&gt;")
      .replacing("\"", with: "&quot;")
      .replacing("'", with: "&apos;")
  }

  /// A `]]>` would end the CDATA section; split it across two sections instead.
  private static func cdataSafe(_ html: String) -> String {
    html.replacing("]]>", with: "]]]]><![CDATA[>")
  }

  /// RSS dates: RFC 822, English names and UTC whatever the Mac's locale and time zone.
  private static func rfc822(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: "UTC")
    formatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
    return formatter.string(from: date)
  }

}

// MARK: - FeedReader

/// Collects each item's version and download URL as `XMLParser` walks a feed. The version is
/// Sparkle's element, or the enclosure's attribute, which Sparkle also accepts.
private final class FeedReader: NSObject, XMLParserDelegate {

  // MARK: Internal

  struct Item {
    var version: String?
    var url: String?
  }

  private(set) var isRSS = false
  private(set) var items = [Item]()

  func parser(
    _: XMLParser,
    didStartElement element: String,
    namespaceURI _: String?,
    qualifiedName _: String?,
    attributes: [String: String] = [:],
  ) {
    switch element {
    case "rss": isRSS = true
    case "item": items.append(Item())
    case "enclosure": didFindEnclosure(attributes)
    case "sparkle:version": text = ""
    default: break
    }
  }

  func parser(_: XMLParser, foundCharacters string: String) {
    text?.append(string)
  }

  func parser(_: XMLParser, didEndElement element: String, namespaceURI _: String?, qualifiedName _: String?) {
    guard element == "sparkle:version", let version = text?.trimmingCharacters(in: .whitespacesAndNewlines) else {
      return
    }

    text = nil
    updateLastItem { $0.version = version }
  }

  // MARK: Private

  /// The text of the `sparkle:version` element being read; nil outside one.
  private var text: String?

  private func didFindEnclosure(_ attributes: [String: String]) {
    updateLastItem { item in
      item.url = attributes["url"]
      item.version = item.version ?? attributes["sparkle:version"]
    }
  }

  private func updateLastItem(_ change: (inout Item) -> Void) {
    guard !items.isEmpty else {
      return
    }

    change(&items[items.count - 1])
  }

}
