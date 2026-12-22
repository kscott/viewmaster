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
    func `a new window has no place to go back to`() {
      #expect(WindowState().place == nil)
    }

    @Test
    func `a new window's sidebar has the default width`() {
      #expect(WindowState().sidebarWidth == WindowState.defaultSidebarWidth)
    }
  }

  struct Reconciling {

    // MARK: Internal

    @Test
    func `an expanded folder that's gone stops being expanded`() {
      let state = WindowState(expanded: [projects, archive])

      #expect(state.reconciled(with: listingOnlyProjects).expanded == [projects])
    }

    @Test
    func `a selection that's gone is kept so the pane can say so`() {
      let state = WindowState(selection: archive)

      #expect(state.reconciled(with: listingOnlyProjects).selection == archive)
    }

    @Test
    func `the listed folder holding the selection is opened so the selection shows`() {
      let state = WindowState(selection: projects.appendingPathComponent("README.md"))

      #expect(state.reconciled(with: listingOnlyProjects).expanded == [projects])
    }

    @Test
    func `a folder holding the selection that's gone stays closed`() {
      let state = WindowState(selection: archive.appendingPathComponent("old.md"))

      #expect(state.reconciled(with: listingOnlyProjects).expanded.isEmpty)
    }

    // MARK: Private

    private let notes = URL(fileURLWithPath: "/notes", isDirectory: true)

    private var projects: URL {
      notes.appendingPathComponent("Projects", isDirectory: true)
    }

    private var archive: URL {
      notes.appendingPathComponent("Archive", isDirectory: true)
    }

    private var listingOnlyProjects: FolderTree {
      let item = FolderItem(entry: FolderEntry(url: projects, isFolder: true, resolvedURL: projects))
      return FolderTree(root: notes).replacingContents(of: notes, with: .items([item]))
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
        place: PagePlace(file: notes.appendingPathComponent("plan.md"), offset: 412.5),
      )

      let stored = try JSONEncoder().encode(state)

      #expect(try JSONDecoder().decode(WindowState.self, from: stored) == state)
    }

    @Test
    func `state stored before places were remembered reads back with everything else it held`() throws {
      let stored = Data("""
        {"selection":"file:///notes/plan.md","expanded":["file:///notes/projects/"],\
        "sidebarWidth":310,"isSidebarVisible":false}
        """.utf8)

      let expected = try WindowState(
        selection: #require(URL(string: "file:///notes/plan.md")),
        expanded: [#require(URL(string: "file:///notes/projects/"))],
        sidebarWidth: 310,
        isSidebarVisible: false,
      )

      #expect(try JSONDecoder().decode(WindowState.self, from: stored) == expected)
    }
  }
}
