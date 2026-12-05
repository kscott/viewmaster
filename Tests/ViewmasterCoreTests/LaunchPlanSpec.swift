import Foundation
import Testing
@testable import ViewmasterCore

enum LaunchPlanSpec {

  // MARK: Internal

  struct HandedIn {
    @Test
    func `folders handed in open, each in its own window`() {
      let plan = LaunchPlan(handedIn: [notes, docs], previouslyOpen: [], defaultFolder: nil, defaultFolderExists: false)

      #expect(plan == .open([notes, docs]))
    }

    @Test
    func `folders handed in open instead of last time's windows`() {
      let plan = LaunchPlan(handedIn: [docs], previouslyOpen: [notes], defaultFolder: nil, defaultFolderExists: false)

      #expect(plan == .open([docs]))
    }

    @Test
    func `folders handed in open instead of the default folder`() {
      let plan = LaunchPlan(handedIn: [docs], previouslyOpen: [], defaultFolder: notes, defaultFolderExists: true)

      #expect(plan == .open([docs]))
    }

    @Test
    func `folders handed in open even when the default folder is missing`() {
      let plan = LaunchPlan(handedIn: [docs], previouslyOpen: [], defaultFolder: notes, defaultFolderExists: false)

      #expect(plan == .open([docs]))
    }
  }

  struct Restoring {
    @Test
    func `last time's windows come back in their order`() {
      let plan = LaunchPlan(handedIn: [], previouslyOpen: [docs, notes], defaultFolder: nil, defaultFolderExists: false)

      #expect(plan == .open([docs, notes]))
    }

    @Test
    func `last time's windows come back instead of the default folder`() {
      let plan = LaunchPlan(handedIn: [], previouslyOpen: [docs], defaultFolder: notes, defaultFolderExists: true)

      #expect(plan == .open([docs]))
    }
  }

  struct DefaultFolder {
    @Test
    func `the default folder opens when nothing else says where to start`() {
      let plan = LaunchPlan(handedIn: [], previouslyOpen: [], defaultFolder: notes, defaultFolderExists: true)

      #expect(plan == .open([notes]))
    }

    @Test
    func `a default folder that's gone is reported by name`() {
      let plan = LaunchPlan(handedIn: [], previouslyOpen: [], defaultFolder: notes, defaultFolderExists: false)

      #expect(plan == .reportMissingDefault(notes))
    }

    @Test
    func `with no default folder set the app asks for one`() {
      let plan = LaunchPlan(handedIn: [], previouslyOpen: [], defaultFolder: nil, defaultFolderExists: false)

      #expect(plan == .askForFolder)
    }
  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)
  private static let docs = URL(fileURLWithPath: "/Users/ken/dev/penventory/docs", isDirectory: true)

}
