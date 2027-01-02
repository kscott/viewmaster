import Foundation
import Testing
@testable import ViewmasterRelease

// MARK: - ReleaseToolSpec

enum ReleaseToolSpec {

  // MARK: Internal

  struct Notes {
    @Test
    func `the notes come back as HTML`() throws {
      let file = try TextFile("Faster.")
      #expect(ReleaseTool.run(["notes", "0.2.0", file.path]).output.contains("<p>Faster.</p>"))
    }

    @Test
    func `notes that aren't there are an error naming the file`() {
      #expect(ReleaseTool.run(["notes", "0.2.0", "/nowhere/0.2.0.md"]).errors.contains("/nowhere/0.2.0.md"))
    }
  }

  struct Rises {
    @Test(arguments: ["0.1.0", "none"])
    func `a version above the published one, or the first, is fine`(published: String) {
      #expect(ReleaseTool.run(["rises", "0.2.0", published]).code == 0)
    }

    @Test
    func `the published version again isn't`() {
      #expect(ReleaseTool.run(["rises", "0.2.0", "0.2.0"]).code == 1)
    }

    @Test
    func `something that isn't a version is named in the error`() {
      #expect(ReleaseTool.run(["rises", "two", "none"]).errors.contains("two"))
    }
  }

  struct Name {
    @Test
    func `a release's name comes back`() {
      #expect(ReleaseTool.run(["name", "0.5.0"]).output == "0.5.0 beta")
    }
  }

  struct Feed {
    @Test
    func `the feed it writes passes its own check`() throws {
      let notes = try TextFile("Faster.")
      let feed = try TextFile(ReleaseTool.run(appcast(notes: notes.path)).output)
      #expect(ReleaseTool.run(["verify-feed", "--version", "0.2.0", "--url", address, feed.path]).code == 0)
    }

    @Test
    func `a feed without the version fails the check`() throws {
      let feed = try TextFile("<rss/>")
      #expect(ReleaseTool.run(["verify-feed", "--version", "0.2.0", "--url", address, feed.path]).code == 1)
    }

    @Test(arguments: [("--length", "long"), ("--url", ""), ("--date", "yesterday")])
    func `an option it can't read is named in the error`(option: String, value: String) throws {
      let notes = try TextFile("Faster.")
      #expect(ReleaseTool.run(appcast(notes: notes.path, changing: option, to: value)).errors.contains(option))
    }

    @Test
    func `an option left out is named in the error`() {
      #expect(ReleaseTool.run(["appcast", "--version", "0.2.0"]).errors.contains("--url"))
    }
  }

  struct Usage {
    @Test(arguments: [[], ["publish"], ["notes", "0.2.0"]])
    func `anything else says how it's used`(arguments: [String]) {
      #expect(ReleaseTool.run(arguments).errors.contains("usage: viewmaster-release"))
    }
  }

  // MARK: Private

  private static let address = "https://example.com/Viewmaster-0.2.0.dmg"

  private static func appcast(notes: String, changing option: String? = nil, to value: String = "") -> [String] {
    let options = [
      ("--version", "0.2.0"),
      ("--url", address),
      ("--length", "1024"),
      ("--signature", "abc="),
      ("--notes", notes),
      ("--date", "2026-12-27T17:00:00Z"),
    ]

    return ["appcast"] + options.flatMap { [$0, $0 == option ? value : $1] }
  }

}

// MARK: - TextFile

/// A file holding `text`, removed when the test is done with it.
private final class TextFile {

  // MARK: Lifecycle

  init(_ text: String) throws {
    path = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).txt").path
    try Data(text.utf8).write(to: URL(fileURLWithPath: path))
  }

  deinit {
    try? FileManager.default.removeItem(atPath: path)
  }

  // MARK: Internal

  let path: String

}
