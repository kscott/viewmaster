import Foundation
import Testing
@testable import ViewmasterCore

enum LaunchPlanSpec {

  // MARK: Internal

  struct HandedIn {
    @Test
    func `folders handed in open, each in its own window`() {
      let plan = LaunchPlan(
        handedIn: [fresh(notes), fresh(docs)],
        previouslyOpen: open(),
        defaultFolder: nil,
        defaultFolderExists: false,
      )

      #expect(plan == .open([fresh(notes), fresh(docs)]))
    }

    @Test
    func `a note handed in shows in its folder's window as it was last time`() {
      let wide = OpenFolders.Window(folder: notes, state: WindowState(sidebarWidth: 310))

      let shown = OpenFolders.Window(
        folder: notes,
        state: WindowState(selection: onPlan.state.selection, sidebarWidth: 310),
      )

      let plan = LaunchPlan(
        handedIn: [onPlan],
        previouslyOpen: open(wide),
        defaultFolder: nil,
        defaultFolderExists: false,
      )

      #expect(plan == .open([shown]))
    }

    @Test
    func `notes handed in from one folder share a window, showing the last`() {
      let onToday = OpenFolders.Window(
        folder: notes,
        state: WindowState(selection: notes.appendingPathComponent("today.md")),
      )

      let plan = LaunchPlan(
        handedIn: [onPlan, onToday],
        previouslyOpen: open(),
        defaultFolder: nil,
        defaultFolderExists: false,
      )

      #expect(plan == .open([onToday]))
    }

    @Test
    func `folders handed in open instead of last time's windows`() {
      let plan = LaunchPlan(
        handedIn: [fresh(docs)],
        previouslyOpen: open(fresh(notes)),
        defaultFolder: nil,
        defaultFolderExists: false,
      )

      #expect(plan == .open([fresh(docs)]))
    }

    @Test
    func `a folder handed in that was open last time comes back as it was`() {
      let plan = LaunchPlan(
        handedIn: [fresh(notes)],
        previouslyOpen: open(onPlan),
        defaultFolder: nil,
        defaultFolderExists: false,
      )

      #expect(plan == .open([onPlan]))
    }

    @Test
    func `folders handed in open instead of the default folder`() {
      let plan = LaunchPlan(handedIn: [fresh(docs)], previouslyOpen: open(), defaultFolder: notes, defaultFolderExists: true)

      #expect(plan == .open([fresh(docs)]))
    }

    @Test
    func `folders handed in open even when the default folder is missing`() {
      let plan = LaunchPlan(handedIn: [fresh(docs)], previouslyOpen: open(), defaultFolder: notes, defaultFolderExists: false)

      #expect(plan == .open([fresh(docs)]))
    }
  }

  struct Restoring {
    @Test
    func `last time's windows come back in their order`() {
      let last = open(fresh(docs), onPlan)

      let plan = LaunchPlan(handedIn: [], previouslyOpen: last, defaultFolder: nil, defaultFolderExists: false)

      #expect(plan == .open([fresh(docs), onPlan]))
    }

    @Test
    func `two windows on one folder each come back as they were`() {
      let last = open(onPlan, fresh(notes))

      let plan = LaunchPlan(handedIn: [], previouslyOpen: last, defaultFolder: nil, defaultFolderExists: false)

      #expect(plan == .open([onPlan, fresh(notes)]))
    }

    @Test
    func `last time's windows come back instead of the default folder`() {
      let plan = LaunchPlan(
        handedIn: [],
        previouslyOpen: open(fresh(docs)),
        defaultFolder: notes,
        defaultFolderExists: true,
      )

      #expect(plan == .open([fresh(docs)]))
    }
  }

  struct DefaultFolder {
    @Test
    func `the default folder opens when nothing else says where to start`() {
      let plan = LaunchPlan(handedIn: [], previouslyOpen: open(), defaultFolder: notes, defaultFolderExists: true)

      #expect(plan == .open([fresh(notes)]))
    }

    @Test
    func `a default folder that's gone is reported by name`() {
      let plan = LaunchPlan(handedIn: [], previouslyOpen: open(), defaultFolder: notes, defaultFolderExists: false)

      #expect(plan == .reportMissingDefault(notes))
    }

    @Test
    func `with no default folder set the app asks for one`() {
      let plan = LaunchPlan(handedIn: [], previouslyOpen: open(), defaultFolder: nil, defaultFolderExists: false)

      #expect(plan == .askForFolder)
    }
  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)
  private static let docs = URL(fileURLWithPath: "/Users/ken/dev/penventory/docs", isDirectory: true)

  /// A window on Notes with a note showing.
  private static var onPlan: OpenFolders.Window {
    .init(folder: notes, state: WindowState(selection: notes.appendingPathComponent("plan.md")))
  }

  private static func fresh(_ folder: URL) -> OpenFolders.Window {
    .init(folder: folder, state: WindowState())
  }

  private static func open(_ windows: OpenFolders.Window...) -> OpenFolders {
    OpenFolders(windows: windows)
  }

}
