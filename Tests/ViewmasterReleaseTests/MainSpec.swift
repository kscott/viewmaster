import Foundation
import Testing

// MARK: - MainSpec

/// `viewmaster-release` as `scripts/release` runs it.
struct MainSpec {

  // MARK: Internal

  @Test
  func `an answer is printed, and the command succeeds`() throws {
    let notes = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).md")
    try Data("Faster.".utf8).write(to: notes)
    defer { try? FileManager.default.removeItem(at: notes) }
    #expect(try run(["notes", "0.2.0", notes.path]) == Ending(output: "<p>Faster.</p>", errors: "", code: 0))
  }

  @Test
  func `a problem is printed as an error, and the command fails`() throws {
    let message = "release: VERSION is 0.1.0, but 0.1.0 is already published. Raise VERSION."
    #expect(try run(["rises", "0.1.0", "0.1.0"]) == Ending(output: "", errors: message, code: 1))
  }

  // MARK: Private

  /// What the command printed, without the line ends around it, and its exit code.
  private struct Ending: Equatable {
    let output: String
    let errors: String
    let code: Int32
  }

  private func run(_ arguments: [String]) throws -> Ending {
    let built = Bundle(for: Marker.self).bundleURL.deletingLastPathComponent()
    let output = Pipe()
    let errors = Pipe()
    let tool = Process()
    tool.executableURL = built.appending(path: "viewmaster-release")
    tool.arguments = arguments
    tool.standardOutput = output
    tool.standardError = errors
    try tool.run()
    tool.waitUntilExit()
    return Ending(output: text(from: output), errors: text(from: errors), code: tool.terminationStatus)
  }

  private func text(from pipe: Pipe) -> String {
    String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
      .trimmingCharacters(in: .whitespacesAndNewlines)
  }

}

// MARK: - Marker

private final class Marker { }
