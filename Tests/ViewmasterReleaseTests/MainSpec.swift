import Foundation
import Testing

// MARK: - MainSpec

/// `viewmaster-release` as `scripts/release` runs it.
struct MainSpec {
  @Test
  func `a command it doesn't know ends in an error`() throws {
    let built = Bundle(for: Marker.self).bundleURL.deletingLastPathComponent()
    let tool = Process()
    tool.executableURL = built.appending(path: "viewmaster-release")
    tool.arguments = ["no-such-command"]
    tool.standardError = Pipe()
    try tool.run()
    tool.waitUntilExit()
    #expect(tool.terminationStatus != 0)
  }
}

// MARK: - Marker

private final class Marker { }
