import Apex
import Foundation
import Testing
@testable import ViewmasterCore

enum RenderSettingsSpec {

  // MARK: Internal

  struct MarkedProfile {
    @Test
    func `headings get IDs`() {
      #expect(option(\.generate_header_ids))
    }

    @Test
    func `raw HTML is kept`() {
      #expect(option(\.unsafe))
    }

    @Test
    func `file includes are on`() {
      #expect(option(\.enable_file_includes))
    }

    @Test
    func `front matter is left out of the page`() {
      #expect(option(\.strip_metadata))
    }

    @Test
    func `includes and images resolve from the note's folder`() {
      let base = RenderSettings.marked.withOptions(folder: notes) { String(cString: $0.base_directory) }

      #expect(base == "/notes/projects")
    }
  }

  struct DepartsFromMarked {
    @Test
    func `tilde and caret don't mark subscript or superscript`() {
      #expect(!option(\.enable_sup_sub))
    }

    @Test
    func `nor do they in release notes`() {
      #expect(!RenderSettings.releaseNotes.withOptions(folder: notes) { $0.enable_sup_sub })
    }
  }

  struct StaysLocal {
    @Test
    func `plugins are off`() {
      #expect(!option(\.enable_plugins))
    }

    @Test
    func `external plugins aren't looked for`() {
      #expect(!option(\.allow_external_plugin_detection))
    }

    @Test
    func `no external syntax highlighter is run`() {
      #expect(RenderSettings.marked.withOptions(folder: notes) { $0.code_highlighter == nil })
    }
  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/notes/projects", isDirectory: true)

  private static func option(_ field: KeyPath<apex_options, Bool>) -> Bool {
    RenderSettings.marked.withOptions(folder: notes) { $0[keyPath: field] }
  }

}
