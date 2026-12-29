import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
@MainActor
struct FolderSplitViewControllerSpec {
  @Test
  func `hiding the sidebar is remembered`() async throws {
    let window = try await TestWindow()
    try #require(window.window.contentViewController as? NSSplitViewController).toggleSidebar(nil)
    try await window.wait { !window.model.state.isSidebarVisible }
  }

  @Test
  func `the first click on the page in a window behind counts`() async throws {
    let window = try await TestWindow()
    let split = try #require(window.window.contentViewController as? NSSplitViewController)
    let pane = try #require(split.splitViewItems.last?.viewController.view)
    #expect(([pane] + pane.subviews)
      .contains { "\(Swift.type(of: $0))".hasPrefix("FirstClick") && $0.acceptsFirstMouse(for: nil) })
  }

  @Test
  func `a sidebar dragged wider is remembered`() async throws {
    let window = try await TestWindow()
    let split = try #require(window.window.contentViewController as? NSSplitViewController)
    split.splitView.setPosition(320, ofDividerAt: 0)
    try await window.wait { window.model.state.sidebarWidth == 320 }
  }

  @Test
  func `the width he dragged it to stays when the window shows again`() async throws {
    let window = try await TestWindow()
    let split = try #require(window.window.contentViewController as? NSSplitViewController)
    let sidebar = try #require(split.splitViewItems.first?.viewController.view)
    split.splitView.setPosition(320, ofDividerAt: 0)
    let dragged = sidebar.frame.width
    window.window.orderOut(nil)
    window.window.showForTest()
    #expect(sidebar.frame.width == dragged)
  }

  @Test
  func `a window opened with a remembered width has it, and still remembers the same one`() throws {
    let folder = try TestFolder()
    let mac = TestSurroundings()
    let window = OpenFolders.Window(folder: folder.url, state: WindowState(sidebarWidth: 320))
    mac.defaults.set(OpenFolders(windows: [window]).stored, forKey: "openFolders")
    let app = mac.launch()
    #expect(mac.controllers.map(\.model.state.sidebarWidth) == [320], "\(app)")
  }
}
