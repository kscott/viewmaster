import Foundation
import Testing
@testable import ViewmasterCore

enum AppcastSpec {

  // MARK: Internal

  struct Writing {
    @Test
    func `the feed is well-formed XML`() throws {
      #expect(XMLParser(data: Data(try xml().utf8)).parse())
    }

    @Test
    func `the item carries the version Sparkle compares`() throws {
      #expect(try xml().contains("<sparkle:version>0.2.0</sparkle:version>"))
    }

    @Test
    func `the item carries the version people see`() throws {
      #expect(try xml().contains("<sparkle:shortVersionString>0.2.0</sparkle:shortVersionString>"))
    }

    @Test
    func `the item says which macOS it needs`() throws {
      #expect(try xml().contains("<sparkle:minimumSystemVersion>26.0</sparkle:minimumSystemVersion>"))
    }

    @Test
    func `the enclosure carries the download, its size and its signature`() throws {
      #expect(
        try xml().contains(
          #"<enclosure url="https://example.com/v0.2.0/Viewmaster.dmg" length="1234" type="application/octet-stream" sparkle:edSignature="c2ln+bmF0/dXJl=="/>"#
        )
      )
    }

    @Test
    func `the notes go in as HTML`() throws {
      #expect(try xml().contains("<description><![CDATA[<ul>"))
    }

    @Test
    func `the date is RFC 822 in UTC, whatever the Mac's locale`() throws {
      #expect(try xml().contains("<pubDate>Sat, 12 Dec 2026 17:00:00 +0000</pubDate>"))
    }

    @Test
    func `characters that mean something in XML are escaped`() throws {
      #expect(try xml(url: "https://example.com/get?a=1&b=2").contains(#"url="https://example.com/get?a=1&amp;b=2""#))
    }

    @Test
    func `notes containing the end of a CDATA section can't end it early`() throws {
      let feed = try xml(notes: "Use `]]>` carefully.")
      #expect(XMLParser(data: Data(feed.utf8)).parse())
    }
  }

  // MARK: Private

  private static let version = AppVersion(major: 0, minor: 2, patch: 0)

  /// 2026-12-12 17:00:00 UTC.
  private static let published = Date(timeIntervalSince1970: 1_797_094_800)

  private static func xml(
    url: String = "https://example.com/v0.2.0/Viewmaster.dmg",
    notes: String = "- Folders open faster.",
  ) throws -> String {
    let releaseNotes = try ReleaseNotes(markdown: notes, version: version, folder: URL(fileURLWithPath: NSTemporaryDirectory()))
    let item = try AppcastItem(
      version: version,
      downloadURL: #require(URL(string: url)),
      length: 1234,
      signature: "c2ln+bmF0/dXJl==",
      notes: releaseNotes,
      publishedAt: published,
    )

    return Appcast(item: item).xml
  }

}
