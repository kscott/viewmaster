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
    func `a new window's text is the normal size`() {
      #expect(WindowState().textSize == nil)
    }

    @Test
    func `a new window's picture isn't zoomed`() {
      #expect(WindowState().zoom == nil)
    }

    @Test
    func `a new window leaves hidden items out`() {
      #expect(!WindowState().showsHiddenItems)
    }

    @Test
    func `a new window's sidebar has the default width`() {
      #expect(WindowState().sidebarWidth == WindowState.defaultSidebarWidth)
    }
  }

  struct LeavingAPage {

    // MARK: Internal

    @Test
    func `another selection starts at its top`() {
      var state = reading
      state.selection = todo

      #expect(state.place == nil)
    }

    @Test
    func `another selection starts at the normal text size`() {
      var state = reading
      state.selection = todo

      #expect(state.textSize == nil)
    }

    @Test
    func `another selection isn't zoomed`() {
      var state = WindowState(selection: plan, zoom: .fit, pageZoom: TextSize(percent: 150))
      state.selection = todo

      #expect(state == WindowState(selection: todo))
    }

    @Test
    func `nothing selected is another page too`() {
      var state = reading
      state.selection = nil

      #expect(state == WindowState())
    }

    @Test
    func `the same selection again keeps the place and the text size`() {
      var state = reading
      state.selection = plan

      #expect(state == reading)
    }

    // MARK: Private

    private let plan = URL(fileURLWithPath: "/notes/plan.md")
    private let todo = URL(fileURLWithPath: "/notes/todo.md")

    private var reading: WindowState {
      WindowState(
        selection: plan,
        place: PagePlace(file: plan, position: .scrolled(PageOffset(down: 412.5))),
        textSize: TextSize(percent: 150),
      )
    }

  }

  struct HiddenItems {

    // MARK: Internal

    @Test
    func `showing hidden items changes nothing else`() {
      var state = WindowState(selection: plan, textSize: TextSize(percent: 150))
      state.showsHiddenItems = true

      #expect(state == WindowState(selection: plan, textSize: TextSize(percent: 150), showsHiddenItems: true))
    }

    @Test
    func `hidden again, the state is as it was before they showed`() {
      var state = WindowState(selection: plan, showsHiddenItems: true)
      state.showsHiddenItems = false

      #expect(state == WindowState(selection: plan))
    }

    @Test
    func `another selection still shows them`() {
      var state = WindowState(selection: plan, showsHiddenItems: true)
      state.selection = nil

      #expect(state.showsHiddenItems)
    }

    // MARK: Private

    private let plan = URL(fileURLWithPath: "/notes/.drafts/plan.md")

  }

  struct Thumbnails {

    // MARK: Internal

    @Test
    func `a new window leaves them out`() {
      #expect(!WindowState().showsThumbnails)
    }

    @Test
    func `another file starts without them`() {
      var state = WindowState(selection: manual, showsThumbnails: true)
      state.selection = nil

      #expect(!state.showsThumbnails)
    }

    @Test
    func `hidden again, the state is as it was before they showed`() {
      var state = WindowState(selection: manual, showsThumbnails: true)
      state.showsThumbnails = false

      #expect(state == WindowState(selection: manual))
    }

    // MARK: Private

    private let manual = URL(fileURLWithPath: "/notes/manual.pdf")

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
        place: PagePlace(file: notes.appendingPathComponent("plan.md"), position: .scrolled(PageOffset(down: 412.5))),
        textSize: TextSize(percent: 150),
        zoom: .percent(40),
        pageZoom: TextSize(percent: 175),
        showsHiddenItems: true,
        showsThumbnails: true,
      )

      let stored = try JSONEncoder().encode(state)

      #expect(try JSONDecoder().decode(WindowState.self, from: stored) == state)
    }

    @Test
    func `state stored before places and text sizes were remembered reads back with everything else it held`() throws {
      let stored = Data("""
        {"selection":"file:///notes/plan.md","expanded":["file:///notes/projects/"],\
        "sidebarWidth":310,"isSidebarVisible":false}
        """.utf8)

      let expected = WindowState(
        selection: URL(filePath: "/notes/plan.md"),
        expanded: [URL(filePath: "/notes/projects/", directoryHint: .isDirectory)],
        sidebarWidth: 310,
        isSidebarVisible: false,
      )

      #expect(try JSONDecoder().decode(WindowState.self, from: stored) == expected)
    }
  }
}
