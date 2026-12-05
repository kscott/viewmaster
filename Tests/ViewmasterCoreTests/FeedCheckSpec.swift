import Foundation
import Testing
@testable import ViewmasterCore

enum FeedCheckSpec {

  // MARK: Internal

  struct Messages {
    @Test
    func `a listed version has nothing to report`() throws {
      #expect(try FeedCheck.listed.message(version: version, downloadURL: url()) == nil)
    }

    @Test
    func `a feed missing the version says what it lists instead`() throws {
      #expect(
        try FeedCheck.missing(found: ["0.1.0"]).message(version: version, downloadURL: url())
          == "The published feed doesn't list 0.2.0 at https://example.com/0.2.0.dmg. It lists: 0.1.0."
      )
    }

    @Test
    func `a feed listing nothing says so`() throws {
      #expect(
        try FeedCheck.missing(found: []).message(version: version, downloadURL: url())
          == "The published feed doesn't list 0.2.0 at https://example.com/0.2.0.dmg. It lists: nothing."
      )
    }

    @Test
    func `an unreadable feed says it isn't a feed`() throws {
      #expect(
        try FeedCheck.unreadable.message(version: version, downloadURL: url())
          == "What the feed URL returned isn't an update feed."
      )
    }
  }

  // MARK: Private

  private static let version = AppVersion(major: 0, minor: 2, patch: 0)

  private static func url() throws -> URL {
    try #require(URL(string: "https://example.com/0.2.0.dmg"))
  }

}
