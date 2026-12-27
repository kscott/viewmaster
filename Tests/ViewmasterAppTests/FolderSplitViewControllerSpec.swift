import AppKit
import Testing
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
  func `the toolbar offers only what it shows`() async throws {
    let window = try await TestWindow()
    let toolbar = try #require(window.window.toolbar)
    let offered = toolbar.delegate?.toolbarAllowedItemIdentifiers?(toolbar)
    #expect(offered == toolbar.delegate?.toolbarDefaultItemIdentifiers?(toolbar))
  }
}
