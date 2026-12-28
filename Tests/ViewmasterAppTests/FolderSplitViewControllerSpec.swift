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
    split.splitView.setPosition(320, ofDividerAt: 0)
    window.window.orderOut(nil)
    window.window.showForTest()
    #expect(split.splitViewItems.first?.viewController.view.frame.width == 320)
  }
}
