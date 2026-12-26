import Foundation
import Testing
@testable import ViewmasterCore

enum OpenFoldersSpec {

  // MARK: Internal

  struct Asking {
    @Test
    func `an open folder gives back its window`() {
      let open = OpenFolders(windows: [.init(folder: notes, state: plan)])

      #expect(open.window(for: notes) == .init(folder: notes, state: plan))
    }

    @Test
    func `a folder that wasn't open starts fresh`() {
      let open = OpenFolders(windows: [.init(folder: notes, state: plan)])

      #expect(open.window(for: docs) == .init(folder: docs, state: WindowState()))
    }

    @Test
    func `a folder open in two windows gives back the first`() {
      let open = OpenFolders(windows: [.init(folder: notes, state: plan), .init(folder: notes, state: WindowState())])

      #expect(open.window(for: notes).state == plan)
    }
  }

  struct Storage {
    @Test
    func `open folders survive being stored and read back`() {
      let open = OpenFolders(windows: [.init(folder: notes, state: plan), .init(folder: docs, state: WindowState())])

      #expect(OpenFolders(stored: open.stored) == open)
    }

    @Test
    func `windows stored before places and text sizes were remembered still come back`() {
      let stored = Data("""
        {"windows":[{"folder":"file:///Users/ken/Notes/","state":\
        {"sidebarWidth":240,"isSidebarVisible":true,"expanded":[]}}]}
        """.utf8)

      #expect(OpenFolders(stored: stored) == OpenFolders(windows: [.init(folder: notes, state: WindowState())]))
    }

    @Test
    func `a text size that can't be read doesn't lose the windows`() {
      let stored = Data("""
        {"windows":[{"folder":"file:///Users/ken/Notes/","state":\
        {"sidebarWidth":240,"isSidebarVisible":true,"expanded":[],"textSize":"huge"}}]}
        """.utf8)

      #expect(OpenFolders(stored: stored).windows.map(\.folder) == [notes])
    }

    @Test
    func `nothing stored means no folders`() {
      #expect(OpenFolders(stored: nil) == OpenFolders())
    }

    @Test
    func `a state that can't be stored comes back as no folders`() {
      let open = OpenFolders(windows: [.init(folder: notes, state: WindowState(sidebarWidth: .infinity))])

      #expect(OpenFolders(stored: open.stored) == OpenFolders())
    }

    @Test
    func `unreadable stored data means no folders`() {
      #expect(OpenFolders(stored: Data("not json".utf8)) == OpenFolders())
    }
  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)
  private static let docs = URL(fileURLWithPath: "/Users/ken/dev/penventory/docs", isDirectory: true)

  private static var plan: WindowState {
    WindowState(selection: notes.appendingPathComponent("plan.md"), sidebarWidth: 310, isSidebarVisible: false)
  }

}
