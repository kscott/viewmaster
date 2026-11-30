import Foundation
import Testing
@testable import ViewmasterCore

enum WindowStateSpec {
  struct Defaults {
    @Test
    func `a new window shows the top folder`() {
      #expect(WindowState().selection == nil)
    }

    @Test
    func `a new window has no folders expanded`() {
      #expect(WindowState().expanded.isEmpty)
    }

    @Test
    func `a new window shows the sidebar`() {
      #expect(WindowState().isSidebarVisible)
    }

    @Test
    func `a new window's sidebar has the default width`() {
      #expect(WindowState().sidebarWidth == WindowState.defaultSidebarWidth)
    }
  }

  struct Storage {
    @Test
    func `a window's state survives being stored and read back`() throws {
      let notes = URL(fileURLWithPath: "/notes", isDirectory: true)
      let state = WindowState(
        selection: notes.appendingPathComponent("plan.md"),
        expanded: [notes.appendingPathComponent("projects", isDirectory: true)],
        sidebarWidth: 310,
        isSidebarVisible: false,
      )

      let stored = try JSONEncoder().encode(state)

      #expect(try JSONDecoder().decode(WindowState.self, from: stored) == state)
    }
  }
}
