import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
@MainActor
struct PaneViewSpec {
  @Test
  func `something slow to show gets a spinner`() async throws {
    let window = try await TestWindow()
    let slow = PageID(item: window.folder.appending(path: "slow.md"), form: .page)

    window.model.loader.load(slow, work: {
      Thread.sleep(forTimeInterval: 1.5)
      return .notReadYet
    }) { _ in }

    try await window.wait { !window.views(NSProgressIndicator.self).isEmpty }
  }

  @Test
  func `colors slow to come get a small spinner`() async throws {
    let window = try await TestWindow()
    window.model.loader.didChangeColoring(isBusy: true)
    try await window.wait { window.views(NSProgressIndicator.self).contains { $0.controlSize == .small } }
  }
}
