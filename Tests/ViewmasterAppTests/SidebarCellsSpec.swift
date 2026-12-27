import AppKit
import Testing
@testable import ViewmasterApp

@Suite(.oneAtATime)
struct SidebarCellsSpec {
  @MainActor
  struct Heading {
    @Test
    func `a folder name too long for the sidebar opens, and heads it`() async throws {
      let name = "a folder with a very long name indeed"
      let window = try await TestWindow(folderName: name)
      let heading = try #require(window.views(NSOutlineView.self).first?.view(atColumn: 0, row: 0, makeIfNecessary: true))
      #expect(heading.subviews.compactMap { ($0 as? NSTextField)?.stringValue } == [name])
    }
  }
}
