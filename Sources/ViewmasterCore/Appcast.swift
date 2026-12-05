import Foundation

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
