import Testing
@testable import ViewmasterCore

enum PaneContentSpec {
  struct ContentsSummary {
    @Test
    func `counts read as plurals`() {
      #expect(PaneContent.contentsSummary(folderCount: 2, fileCount: 0) == "2 folders, 0 files")
    }

    @Test
    func `a count of one reads as singular`() {
      #expect(PaneContent.contentsSummary(folderCount: 1, fileCount: 1) == "1 folder, 1 file")
    }
  }

  struct Messages {
    @Test
    func `an unreadable item names itself and gives the reason`() {
      let problem = PaneProblem(itemName: "plan.md", kind: .unreadable(reason: "Permission denied."))

      #expect(problem.message == "Can’t read “plan.md”. Permission denied.")
    }

    @Test
    func `a missing item says it's no longer there`() {
      #expect(PaneProblem(itemName: "plan.md", kind: .missing).message == "“plan.md” is no longer there.")
    }

    @Test
    func `a missing opened folder says the folder is no longer there`() {
      let problem = PaneProblem(itemName: "Notes", kind: .folderMissing)

      #expect(problem.message == "The folder “Notes” is no longer there.")
    }

    @Test
    func `an empty folder says it's empty`() {
      #expect(PaneProblem(itemName: "Archive", kind: .emptyFolder).message == "“Archive” is empty.")
    }

    @Test
    func `a missing theme file names the file and says to reinstall`() {
      let problem = PaneProblem(itemName: "github.css", kind: .themeMissing)

      #expect(problem.message == "Viewmaster’s theme file “github.css” is missing. Reinstall the app.")
    }
  }
}
