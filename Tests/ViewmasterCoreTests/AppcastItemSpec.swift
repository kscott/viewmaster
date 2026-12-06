import Foundation
import Testing
@testable import ViewmasterCore

enum AppcastItemSpec {

  // MARK: Internal

  struct Valid {
    @Test
    func `an item keeps the release it describes`() throws {
      #expect(try item().downloadURL.absoluteString == dmg)
    }

    @Test
    func `the app needs macOS 26 or later`() throws {
      #expect(try item().minimumSystemVersion == "26.0")
    }
  }

  struct Invalid {
    @Test
    func `an empty download is refused`() {
      #expect(throws: ReleaseProblem.badArgument(name: "length", reason: "must be more than 0")) {
        try item(length: 0)
      }
    }

    @Test
    func `an unsigned download is refused`() {
      #expect(throws: ReleaseProblem.badArgument(name: "signature", reason: "is empty")) {
        try item(signature: "")
      }
    }

    @Test
    func `a download over plain HTTP is refused`() {
      #expect(throws: ReleaseProblem.badArgument(name: "url", reason: "must be https")) {
        try item(url: "http://example.com/Viewmaster.dmg")
      }
    }
  }

  // MARK: Private

  private static let version = AppVersion(major: 0, minor: 2, patch: 0)
  private static let dmg = "https://github.com/kscott/viewmaster/releases/download/v0.2.0/Viewmaster-Installer-0.2.0.dmg"

  @discardableResult
  private static func item(length: Int = 1234, signature: String = "c2lnbmF0dXJl", url: String = dmg) throws -> AppcastItem {
    let notes = try ReleaseNotes(markdown: "- New.", version: version, folder: URL(fileURLWithPath: NSTemporaryDirectory()))
    return try AppcastItem(
      version: version,
      downloadURL: #require(URL(string: url)),
      length: length,
      signature: signature,
      notes: notes,
      publishedAt: Date(timeIntervalSince1970: 0),
    )
  }

}
