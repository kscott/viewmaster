import Foundation
import Testing
@testable import ViewmasterCore

enum SelectionPreviewSpec {

  // MARK: Internal

  struct Window {
    @Test
    func `a window with no folder says no folder is open`() throws {
      let content = SelectionPreview.content(for: nil, in: nil, reader: FolderReader(), theme: .success(try theme()))

      #expect(content == .noFolderOpen)
    }

    @Test
    func `a missing theme is shown instead of the folder`() throws {
      let notes = try TemporaryFolder()
      let missing = PaneProblem(itemName: "github.css", kind: .themeMissing)

      let content = SelectionPreview.content(
        for: nil,
        in: FolderTree(root: notes.url),
        reader: FolderReader(),
        theme: .failure(missing),
      )

      #expect(content == .problem(missing))
    }

    @Test
    func `with a theme the opened folder is shown`() throws {
      let notes = try TemporaryFolder()

      let content = try sidebarPreview(nil, in: FolderTree(root: notes.url))

      #expect(content == .folderPlaceholder(name: notes.url.lastPathComponent, folderCount: 0, fileCount: 0))
    }
  }

  struct SidebarSelection {
    @Test
    func `a selected item the sidebar lists is shown`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("plan.md", "# The plan")
      let tree = FolderTree(root: notes.url).loading(notes.url, with: FolderReader())

      let content = try sidebarPreview(plan, in: tree)

      #expect(page(content)?.fragment.contains("The plan") == true)
    }

    @Test
    func `a selection the sidebar no longer lists says it's no longer there`() throws {
      let notes = try TemporaryFolder()
      let tree = FolderTree(root: notes.url).loading(notes.url, with: FolderReader())

      let content = try sidebarPreview(notes.url.appendingPathComponent("gone.md"), in: tree)

      #expect(content == .problem(PaneProblem(itemName: "gone.md", kind: .missing)))
    }

    @Test
    func `a selection in a folder not yet read waits for the read`() throws {
      let notes = try TemporaryFolder()
      let tree = FolderTree(root: notes.url)

      let content = try sidebarPreview(notes.url.appendingPathComponent("plan.md"), in: tree)

      #expect(content == .notReadYet)
    }

    @Test
    func `a selection in a listed subfolder not yet read waits for the read`() throws {
      let notes = try TemporaryFolder()
      try notes.folder("Later")
      let tree = FolderTree(root: notes.url).loading(notes.url, with: FolderReader())

      let content = try sidebarPreview(notes.url.appendingPathComponent("Later/plan.md"), in: tree)

      #expect(content == .notReadYet)
    }

    @Test
    func `a note in a folder not yet read is shown from disk`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("Later/Deeper/plan.md", "# The plan")

      let content = try sidebarPreview(plan, in: FolderTree(root: notes.url))

      #expect(page(content)?.file == plan)
    }

    @Test
    func `a hidden note is shown though the sidebar doesn't list it`() throws {
      let notes = try TemporaryFolder()
      let hidden = try notes.file(".drafts/plan.md", "# The plan")
      let tree = FolderTree(root: notes.url).loading(notes.url, with: FolderReader())

      let content = try sidebarPreview(hidden, in: tree)

      #expect(page(content)?.file == hidden)
    }

    @Test
    func `a hidden note deleted from a folder the sidebar doesn't list says it was removed`() throws {
      let notes = try TemporaryFolder()
      let drafts = try notes.folder(".drafts")
      let reader = FolderReader()
      let tree = FolderTree(root: notes.url).loading(notes.url, with: reader).loading(drafts, with: reader)

      let content = try sidebarPreview(drafts.appendingPathComponent("plan.md"), in: tree)

      #expect(content == .problem(PaneProblem(itemName: "plan.md", kind: .missing)))
    }

    @Test
    func `a note whose folder was deleted names the folder`() throws {
      let notes = try TemporaryFolder()
      let tree = FolderTree(root: notes.url).loading(notes.url, with: FolderReader())
      let note = notes.url.appendingPathComponent("Projects/README.md")

      #expect(try sidebarPreview(note, in: tree) == .problem(PaneProblem(itemName: "Projects", kind: .missing)))
    }

    @Test
    func `a selection inside an opened folder that's gone says the folder is gone`() throws {
      let notes = try TemporaryFolder()
      let gone = notes.url.appendingPathComponent("gone", isDirectory: true)
      let tree = FolderTree(root: gone).loading(gone, with: FolderReader())

      let content = try sidebarPreview(gone.appendingPathComponent("plan.md"), in: tree)

      #expect(content == .problem(PaneProblem(itemName: "gone", kind: .folderMissing)))
    }

    @Test
    func `a folder that loops back names the folder it leads to`() throws {
      let notes = try TemporaryFolder()
      let loop = try notes.symlink("again", to: notes.url)
      let reader = FolderReader()
      let tree = FolderTree(root: notes.url).loading(notes.url, with: reader).loading(loop, with: reader)

      let content = try sidebarPreview(loop, in: tree)

      let reason = "It loops back to “\(notes.url.lastPathComponent)”."
      #expect(content == .problem(PaneProblem(itemName: "again", kind: .unreadable(reason: reason))))
    }
  }

  struct HiddenItems {
    @Test(arguments: [(false, 0, 1), (true, 1, 2)])
    func `a folder's counts take in hidden items when they show`(isShowing: Bool, folders: Int, files: Int) throws {
      let notes = try TemporaryFolder()
      try notes.file("plan.md")
      try notes.file(".env")
      try notes.folder(".drafts")

      let content = SelectionPreview.content(
        for: nil,
        showingHidden: isShowing,
        in: FolderTree(root: notes.url),
        reader: FolderReader(),
        theme: .success(try theme()),
      )

      let name = notes.url.lastPathComponent
      #expect(content == .folderPlaceholder(name: name, folderCount: folders, fileCount: files))
    }
  }

  struct GitsOwn {
    @Test(arguments: [".git", ".git/README.md"])
    func `git's own isn't shown`(path: String) throws {
      let notes = try TemporaryFolder()
      try notes.file(".git/README.md", "# Secret")
      let item = notes.url.appendingPathComponent(path)

      let content = try sidebarPreview(item, in: FolderTree(root: notes.url))

      #expect(content == .problem(PaneProblem(itemName: item.lastPathComponent, kind: .gitFile)))
    }

    @Test
    func `a link by another name to git's own isn't shown`() throws {
      let notes = try TemporaryFolder()
      let link = try notes.symlink("history.md", to: notes.file(".git/README.md", "# Secret"))

      let content = try sidebarPreview(link, in: FolderTree(root: notes.url))

      #expect(content == .problem(PaneProblem(itemName: "history.md", kind: .gitFile)))
    }

    @Test
    func `a window opened on git's folder doesn't show it`() throws {
      let notes = try TemporaryFolder()
      let git = try notes.file(".git/README.md", "# Secret").deletingLastPathComponent()

      let content = try sidebarPreview(nil, in: FolderTree(root: git))

      #expect(content == .problem(PaneProblem(itemName: ".git", kind: .gitFile)))
    }
  }

  struct TopFolder {
    @Test
    func `with nothing selected the opened folder's README is shown`() throws {
      let notes = try TemporaryFolder()
      try notes.file("README.md", "# Welcome")

      let content = try preview(nil, in: notes)

      #expect(page(content)?.fragment.contains("Welcome") == true)
    }

    @Test
    func `an opened folder without a README shows its placeholder`() throws {
      let notes = try TemporaryFolder()
      try notes.file("plan.md")
      try notes.folder("Projects")

      let content = try preview(nil, in: notes)

      #expect(content == .folderPlaceholder(name: notes.url.lastPathComponent, folderCount: 1, fileCount: 1))
    }

    @Test
    func `an opened folder that's gone says the folder is no longer there`() throws {
      let notes = try TemporaryFolder()
      let gone = notes.url.appendingPathComponent("gone", isDirectory: true)

      let content = SelectionPreview.content(for: nil, in: gone, maker: FilePage(reader: FolderReader(), theme: try theme()))

      #expect(content == .problem(PaneProblem(itemName: "gone", kind: .folderMissing)))
    }
  }

  struct Folders {
    @Test
    func `a selected subfolder shows its own README`() throws {
      let notes = try TemporaryFolder()
      try notes.file("Projects/README.md", "# Projects")
      let projects = item(notes.url.appendingPathComponent("Projects"), isFolder: true)

      let content = try preview(projects, in: notes)

      #expect(page(content)?.fragment.contains("Projects") == true)
    }

    @Test
    func `a subfolder's README is shown as the subfolder's document`() throws {
      let notes = try TemporaryFolder()
      let readme = try notes.file("Projects/README.md", "# Projects")
      let projects = readme.deletingLastPathComponent()

      let content = try preview(item(projects, isFolder: true), in: notes)

      #expect(page(content)?.id == PageID(item: projects, form: .page))
    }

    @Test
    func `a subfolder with only an index page shows it, as the subfolder's document`() throws {
      let notes = try TemporaryFolder()
      let index = try notes.file("Site/index.html", "<p>Hi")
      let site = index.deletingLastPathComponent()

      let content = try page(preview(item(site, isFolder: true), in: notes))

      #expect(content?.drawing == .webFile && content?.id == PageID(item: site, form: .page))
    }

    @Test
    func `a selected subfolder that's gone says it's no longer there`() throws {
      let notes = try TemporaryFolder()
      let gone = item(notes.url.appendingPathComponent("Gone"), isFolder: true)

      #expect(try preview(gone, in: notes) == .problem(PaneProblem(itemName: "Gone", kind: .missing)))
    }
  }

  struct Files {
    @Test
    func `a Markdown file is rendered as a page`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("plan.md", "# The plan")

      let content = try preview(item(plan, isFolder: false), in: notes)

      #expect(page(content)?.fragment.contains("The plan") == true)
    }

    @Test
    func `a file Viewmaster can't show has no preview`() throws {
      let notes = try TemporaryFolder()
      let budget = try notes.file("budget.xlsx")

      #expect(try preview(item(budget, isFolder: false), in: notes) == .noPreview(name: "budget.xlsx"))
    }

    @Test
    func `a file's source is a document of its own`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("plan.md", "# The plan")

      let content = SelectionPreview.content(
        for: plan,
        form: .source,
        in: FolderTree(root: notes.url),
        reader: FolderReader(),
        theme: .success(try theme()),
      )

      #expect(page(content)?.id == PageID(item: plan, form: .source))
    }

    @Test
    func `a Markdown file that can't be read says why`() throws {
      let notes = try TemporaryFolder()
      let file = try notes.data("latin1.md", Data([0xFF, 0xFE]))

      let content = try preview(item(file, isFolder: false), in: notes)

      #expect(content == .problem(PaneProblem(itemName: "latin1.md", kind: .unreadable(reason: "It isn’t UTF-8 text."))))
    }

    @Test
    func `a Markdown file that's gone says it's no longer there`() throws {
      let notes = try TemporaryFolder()
      let gone = item(notes.url.appendingPathComponent("gone.md"), isFolder: false)

      #expect(try preview(gone, in: notes) == .problem(PaneProblem(itemName: "gone.md", kind: .missing)))
    }
  }

  // MARK: Private

  private static func preview(_ selection: FolderItem?, in folder: TemporaryFolder) throws -> PaneContent {
    SelectionPreview.content(for: selection, in: folder.url, maker: FilePage(reader: FolderReader(), theme: try theme()))
  }

  private static func sidebarPreview(_ selection: URL?, in tree: FolderTree) throws -> PaneContent {
    SelectionPreview.content(for: selection, in: tree, reader: FolderReader(), theme: .success(try theme()))
  }

  private static func theme() throws -> ThemeFiles {
    try ThemeFiles(theme: .github, resources: Bundle.module.bundleURL.deletingLastPathComponent())
  }

  private static func item(_ url: URL, isFolder: Bool) -> FolderItem {
    FolderItem(entry: FolderEntry(url: url, isFolder: isFolder, resolvedURL: url))
  }

  private static func page(_ content: PaneContent) -> RenderedPage? {
    switch content {
    case .page(let page):
      page
    default:
      nil
    }
  }

}
