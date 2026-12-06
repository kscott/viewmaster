import Foundation
import Testing
@testable import ViewmasterCore

enum ReleaseNotesSpec {

  // MARK: Internal

  struct Approved {
    @Test
    func `the Markdown is kept as written for the GitHub Release`() throws {
      #expect(try notes(markdown).markdown == markdown)
    }

    @Test
    func `the HTML for the update dialog is the rendered Markdown`() throws {
      #expect(try notes(markdown).html.contains("<li>Folders open faster.</li>"))
    }

    @Test
    func `a first line shaped like metadata stays in the notes`() throws {
      #expect(try notes("The first version: a viewer.\n\n- New.\n").html.contains("The first version: a viewer."))
    }

    @Test
    func `the notes know their version`() throws {
      #expect(try notes(markdown).version == version)
    }
  }

  struct Empty {
    @Test
    func `empty notes are refused`() {
      #expect(throws: ReleaseProblem.notesEmpty(version)) { try notes("") }
    }

    @Test
    func `notes of only whitespace are refused`() {
      #expect(throws: ReleaseProblem.notesEmpty(version)) { try notes("  \n\t\n") }
    }
  }

  // MARK: Private

  private static let version = AppVersion(major: 0, minor: 2, patch: 0)
  private static let markdown = "- Folders open faster.\n"

  private static func notes(_ text: String) throws -> ReleaseNotes {
    try ReleaseNotes(markdown: text, version: version, folder: URL(fileURLWithPath: NSTemporaryDirectory()))
  }

}
