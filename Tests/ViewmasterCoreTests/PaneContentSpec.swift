import Foundation
import Testing
@testable import ViewmasterCore

enum PaneContentSpec {

  // MARK: Internal

  struct ShowsPage {
    @Test
    func `a rendered file is a page`() {
      let file = URL(fileURLWithPath: "/Notes/plan.md")
      let page = RenderedPage(id: PageID(item: file, form: .page), html: "<p>Plan</p>", fragment: "<p>Plan</p>", file: file)

      #expect(PaneContent.page(page).showsPage)
    }

    @Test(arguments: [
      PaneContent.folderPlaceholder(name: "Projects", folderCount: 1, fileCount: 2),
      .noPreview(name: "photo.png"),
      .problem(PaneProblem(itemName: "plan.md", kind: .missing)),
      .noFolderOpen,
      .notReadYet,
    ])
    func `anything else isn't`(content: PaneContent) {
      #expect(!content.showsPage)
    }
  }

  struct CountsItems {
    @Test
    func `a folder's placeholder counts its items`() {
      #expect(PaneContent.folderPlaceholder(name: "Projects", folderCount: 1, fileCount: 2).countsItems)
    }

    @Test
    func `a page doesn't`() {
      let file = URL(fileURLWithPath: "/Notes/plan.md")
      let page = RenderedPage(id: PageID(item: file, form: .page), html: "", fragment: "", file: file)

      #expect(!PaneContent.page(page).countsItems)
    }
  }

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

  struct Headlines {
    @Test
    func `an unreadable item says it can't be read`() {
      #expect(unreadable.headline == "Can’t read “plan.md”")
    }

    @Test
    func `a removed item says it was removed`() {
      #expect(PaneProblem(itemName: "Projects", kind: .missing).headline == "“Projects” was removed")
    }

    @Test
    func `a removed opened folder says the folder was removed`() {
      #expect(PaneProblem(itemName: "Notes", kind: .folderMissing).headline == "The folder “Notes” was removed")
    }

    @Test
    func `an empty file says it's empty`() {
      #expect(PaneProblem(itemName: "todo.txt", kind: .empty).headline == "“todo.txt” is empty")
    }

    @Test
    func `a file past the size limit says it's too big`() {
      #expect(PaneProblem(itemName: "log.txt", kind: .tooBig).headline == "“log.txt” is too big to show")
    }

    @Test
    func `a page whose process died says it stopped`() {
      #expect(pageStopped.headline == "The page for “data.json” stopped working")
    }

    @Test
    func `git's own says it isn't shown`() {
      let problem = PaneProblem(itemName: "config", kind: .gitFile)

      #expect(problem.headline == "Viewmaster doesn’t show what’s inside “.git”")
    }

    @Test
    func `a missing theme file names the file`() {
      #expect(themeMissing.headline == "Viewmaster’s theme file “github.css” is missing")
    }
  }

  struct Details {
    @Test
    func `an unreadable item gives the reason`() {
      #expect(unreadable.detail == "Permission denied.")
    }

    @Test
    func `a missing theme file says to reinstall`() {
      #expect(themeMissing.detail == "Reinstall the app.")
    }

    @Test
    func `a page whose process died says how to try again`() {
      #expect(pageStopped.detail == "Go to another file and back to try again.")
    }

    @Test
    func `a removed item says nothing more than its headline`() {
      #expect(PaneProblem(itemName: "Projects", kind: .missing).detail == nil)
    }
  }

  // MARK: Private

  private static let unreadable = PaneProblem(itemName: "plan.md", kind: .unreadable(reason: "Permission denied."))
  private static let pageStopped = PaneProblem(itemName: "data.json", kind: .pageStopped)
  private static let themeMissing = PaneProblem(itemName: "github.css", kind: .themeMissing)

}
