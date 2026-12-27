import Foundation
import Testing
@testable import ViewmasterCore

enum OpenRequestSpec {

  // MARK: Internal

  struct Files {
    @Test
    func `a note shows in the window whose root is the folder right around it`() {
      #expect(OpenRequest(onPlan, openFolders: [docs, notes]) == .show(item: plan, inWindow: 1))
    }

    /// Ken, 2026-12-26: "the direct parent of the file has to be the root, not visible lower in
    /// another root".
    @Test
    func `a note further down in an open folder gets a new window`() {
      let home = notes.deletingLastPathComponent()

      #expect(OpenRequest(onPlan, openFolders: [home]) == .newWindow(onPlan))
    }

    @Test
    func `a note whose folder isn't open gets a new window`() {
      #expect(OpenRequest(onPlan, openFolders: [docs]) == .newWindow(onPlan))
    }

    @Test
    func `with its folder open twice, a note shows in the window nearer the front`() {
      #expect(OpenRequest(onPlan, openFolders: [notes, notes]) == .show(item: plan, inWindow: 0))
    }

    @Test
    func `a folder is the same one however its path is spelled`() {
      let spelled = URL(fileURLWithPath: "/Users/ken/dev/../Notes", isDirectory: false)

      #expect(OpenRequest(onPlan, openFolders: [spelled]) == .show(
        item: spelled.appendingPathComponent("plan.md"),
        inWindow: 0,
      ))
    }
  }

  struct Folders {
    @Test
    func `a folder gets a new window, even when it's open already`() {
      let asked = OpenFolders.Window(folder: notes, state: WindowState())

      #expect(OpenRequest(asked, openFolders: [notes]) == .newWindow(asked))
    }
  }

  struct HandedIn {
    @Test
    func `a note handed in is selected in the folder holding it`() throws {
      let folder = try TemporaryFolder()
      let plan = try folder.file("Notes/plan.md")

      let window = OpenRequest.window(for: plan, reader: FolderReader())

      #expect([window.folder.path, window.state.selection?.path] == [
        plan.deletingLastPathComponent().standardizedFileURL.path,
        plan.standardizedFileURL.path,
      ])
    }

    @Test
    func `a folder handed in opens with nothing selected`() throws {
      let folder = try TemporaryFolder()
      let notes = try folder.folder("Notes")

      let window = OpenRequest.window(for: notes, reader: FolderReader())

      #expect([window.folder.path, window.state.selection?.path] == [notes.standardizedFileURL.path, nil])
    }

    @Test
    func `something handed in that's gone gets a window on it, which says so`() throws {
      let folder = try TemporaryFolder()
      let gone = folder.url.appendingPathComponent("gone.md")

      #expect(OpenRequest.window(for: gone, reader: FolderReader()) == .init(folder: gone, state: WindowState()))
    }
  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)
  private static let docs = URL(fileURLWithPath: "/Users/ken/dev/penventory/docs", isDirectory: true)
  private static let plan = notes.appendingPathComponent("plan.md")

  private static var onPlan: OpenFolders.Window {
    .init(folder: notes, state: WindowState(selection: plan))
  }

}
