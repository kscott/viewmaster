import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
struct AppDelegateSpec {

  @MainActor
  struct Launching {
    @Test
    func `the default folder opens`() throws {
      let folder = try TestFolder()
      let mac = TestSurroundings(defaultFolder: folder.url)
      _ = mac.launch()
      #expect(mac.shownItems.map(\.?.path) == [folder.url.path])
    }

    @Test
    func `a folder handed in opens instead of the default`() throws {
      let folder = try TestFolder()
      let other = try TestFolder(named: "Other")
      let mac = TestSurroundings(defaultFolder: folder.url)
      _ = mac.launch(handedIn: [other.url])
      #expect(mac.shownItems.map(\.?.lastPathComponent) == ["Other"])
    }

    @Test
    func `last time's windows come back`() throws {
      let folder = try TestFolder()
      let other = try TestFolder(named: "Other")
      let mac = TestSurroundings()
      let windows = [folder, other].map { OpenFolders.Window(folder: $0.url, state: WindowState()) }
      mac.defaults.set(OpenFolders(windows: windows).stored, forKey: "openFolders")
      _ = mac.launch()
      #expect(mac.shownItems.map(\.?.lastPathComponent) == ["Notes", "Other"])
    }

    @Test
    func `each window comes back showing hidden items or not, as it was left`() throws {
      let folder = try TestFolder(files: ["note.md": "# Note", ".hidden.md": "# Hidden"])
      let other = try TestFolder(named: "Other")
      let mac = TestSurroundings()
      let app = mac.launch(handedIn: [folder.url, other.url])
      let model = try #require(mac.controllers.first?.model)
      model.toggleHiddenItems()
      model.select(folder.file(".hidden.md"))

      let later = TestSurroundings()
      later.defaults.set(mac.defaults.data(forKey: "openFolders"), forKey: "openFolders")
      _ = later.launch()
      let states = later.controllers.map(\.model.state)
      #expect(states.map(\.showsHiddenItems) == [true, false], "\(app)")
      #expect(states.first?.selection?.lastPathComponent == ".hidden.md")
    }

    @Test
    func `with no default folder it asks for one`() {
      let mac = TestSurroundings()
      _ = mac.launch()
      #expect(mac.dialogs.map(\.panel.message) == ["Choose a folder to view in Viewmaster."])
    }

    @Test
    func `a default folder that's gone is named in an alert`() {
      let mac = TestSurroundings(defaultFolder: URL(filePath: "/nowhere/Gone"))
      _ = mac.launch()
      #expect(mac.alerts.map(\.messageText) == ["The default folder “Gone” is missing."])
    }

    @Test
    func `a default folder that's a file now counts as gone`() throws {
      let folder = try TestFolder()
      let mac = TestSurroundings(defaultFolder: folder.file("note.md"))
      _ = mac.launch()
      #expect(mac.alerts.map(\.messageText) == ["The default folder “note.md” is missing."])
    }

    @Test
    func `after that alert, Settings opens`() {
      let mac = TestSurroundings(defaultFolder: URL(filePath: "/nowhere/Gone"))
      _ = mac.launch()
      #expect(mac.settingsCount == 1)
    }
  }

  @MainActor
  struct OpenDialog {
    @Test
    func `folders and files can be chosen, several at once`() throws {
      let mac = TestSurroundings()
      _ = mac.launch()
      let panel = try #require(mac.dialogs.first).panel
      #expect([panel.canChooseDirectories, panel.canChooseFiles, panel.allowsMultipleSelection] == [true, true, true])
    }

    @Test
    func `each folder chosen gets a window`() throws {
      let folder = try TestFolder()
      let other = try TestFolder(named: "Other")
      let mac = TestSurroundings()
      let app = mac.launch()
      try #require(mac.dialogs.first).answer([folder.url, other.url])
      #expect(mac.shownItems.map(\.?.lastPathComponent) == ["Notes", "Other"], "\(app)")
    }

    @Test
    func `cancelling with nothing open leaves the empty window`() throws {
      let mac = TestSurroundings()
      let app = mac.launch()
      try #require(mac.dialogs.first).answer([])
      #expect(mac.controllers.map(\.isEmpty) == [true], "\(app)")
    }

    @Test
    func `cancelling with a window open changes nothing`() throws {
      let folder = try TestFolder()
      let mac = TestSurroundings(defaultFolder: folder.url)
      let app = mac.launch()
      app.showOpenDialog()
      try #require(mac.dialogs.first).answer([])
      #expect(mac.controllers.count == 1)
    }

    @Test
    func `the app doesn't quit while the dialog waits`() {
      let mac = TestSurroundings()
      let app = mac.launch()
      #expect(!app.applicationShouldTerminateAfterLastWindowClosed(.shared))
    }

    @Test
    func `with no dialog, the last window's closing quits`() throws {
      let folder = try TestFolder()
      let app = TestSurroundings(defaultFolder: folder.url).launch()
      #expect(app.applicationShouldTerminateAfterLastWindowClosed(.shared))
    }

    @Test
    func `a note can be chosen`() throws {
      let folder = try TestFolder()
      let app = AppDelegate(surroundings: TestSurroundings().surroundings)
      #expect(app.panel(self, shouldEnable: folder.file("note.md")))
    }

    @Test
    func `something it can't show is dimmed`() throws {
      let folder = try TestFolder(files: ["archive.zip": ""])
      let app = AppDelegate(surroundings: TestSurroundings().surroundings)
      #expect(!app.panel(self, shouldEnable: folder.file("archive.zip")))
    }
  }

  @MainActor
  struct Opening {
    @Test
    func `a folder opened goes to the top of Open Recent`() throws {
      let folder = try TestFolder()
      let other = try TestFolder(named: "Other")
      let mac = TestSurroundings(defaultFolder: folder.url)
      mac.launch().open(other.url)
      #expect(mac.recentFolders.folders.map(\.lastPathComponent) == ["Other", "Notes"])
    }

    @Test
    func `a note from a folder already open shows in its window`() throws {
      let folder = try TestFolder()
      let mac = TestSurroundings(defaultFolder: folder.url)
      let app = mac.launch()
      app.application(.shared, open: [folder.file("note.md")])
      #expect(mac.shownItems.map(\.?.lastPathComponent) == ["note.md"])
    }

    @Test
    func `the empty window in front is filled`() throws {
      let folder = try TestFolder()
      let mac = TestSurroundings()
      let app = mac.launch()
      try #require(mac.dialogs.first).answer([])
      mac.windowInFront = mac.controllers.first?.window
      app.open(folder.url)
      #expect(mac.shownItems.map(\.?.lastPathComponent) == ["Notes"])
    }

    @Test
    func `a link to another folder opens a window on it`() throws {
      let folder = try TestFolder()
      let other = try TestFolder(named: "Other")
      let mac = TestSurroundings(defaultFolder: folder.url)
      let app = mac.launch()
      let link = OpenFolders.Window(folder: other.url, state: WindowState())
      mac.controllers.first?.model.navigator.openWindow?(link, .top)
      #expect(mac.shownItems.map(\.?.lastPathComponent) == ["Notes", "Other"], "\(app)")
    }
  }

  @MainActor
  struct Remembering {

    // MARK: Internal

    @Test
    func `a window closed isn't there next time`() throws {
      let mac = TestSurroundings()
      let app = try openTwo(in: mac)
      mac.controllers.first?.close()
      #expect(mac.storedFolders == ["Other"], "\(app)")
    }

    @Test
    func `the windows open at quitting are, though they close too`() throws {
      let mac = TestSurroundings()
      let app = try openTwo(in: mac)
      app.applicationWillTerminate(Notification(name: NSApplication.willTerminateNotification))
      mac.controllers.first?.close()
      #expect(mac.storedFolders == ["Notes", "Other"])
    }

    @Test
    func `the menus act on the window in front`() throws {
      let mac = TestSurroundings()
      let app = try openTwo(in: mac)
      try #require(mac.controllers.first?.window).becomeMain()
      #expect(app.frontWindow.model === mac.controllers.first?.model)
    }

    @Test
    func `when it closes, they act on another`() throws {
      let mac = TestSurroundings()
      let app = try openTwo(in: mac)
      try #require(mac.controllers.first?.window).becomeMain()
      mac.controllers.first?.close()
      #expect(app.frontWindow.model === mac.controllers.last?.model)
    }

    // MARK: Private

    private func openTwo(in mac: TestSurroundings) throws -> AppDelegate {
      let folder = try TestFolder()
      let other = try TestFolder(named: "Other")
      return mac.launch(handedIn: [folder.url, other.url])
    }

  }

}
