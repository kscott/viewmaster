import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
@MainActor
struct FolderSplitViewControllerSpec {

  // MARK: Internal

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
  func `a window opens with its sidebar as wide as remembered`() throws {
    #expect(try sidebar(remembered: 400).drawn - sidebar(remembered: 300).drawn == 100)
  }

  @Test
  func `opening a window doesn't change the width it remembers`() throws {
    #expect(try sidebar(remembered: 320).remembered == 320)
  }

  // MARK: Private

  /// The sidebar's width in a window that remembered this one from the last quit, and what the window
  /// remembers once it has laid itself out again.
  private func sidebar(remembered width: Double) throws -> (drawn: Double, remembered: Double) {
    let folder = try TestFolder()
    let mac = TestSurroundings()
    let stored = OpenFolders.Window(folder: folder.url, state: WindowState(sidebarWidth: width))
    mac.defaults.set(OpenFolders(windows: [stored]).stored, forKey: "openFolders")

    return try withExtendedLifetime(mac.launch()) {
      let controller = try #require(mac.controllers.first)
      let window = try #require(controller.window)
      let split = try #require(window.contentViewController as? NSSplitViewController)
      window.setContentSize(NSSize(width: 1100, height: 600))
      window.layoutIfNeeded()
      let drawn = try #require(split.splitViewItems.first?.viewController.view.frame.width)
      return (drawn, controller.model.state.sidebarWidth)
    }
  }

}
