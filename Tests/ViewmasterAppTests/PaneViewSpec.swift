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

    // Asked for again each time: the folder's watcher may have the note shown again meanwhile.
    try await window.wait {
      window.model.loader.load(slow, work: { .notReadYet }, isWanted: { _ in true }) { _ in }
      return !window.views(NSProgressIndicator.self).isEmpty
    }
  }

  @Test
  func `colors slow to come get a small spinner`() async throws {
    let window = try await TestWindow()
    window.model.loader.didChangeColoring(isBusy: true)
    try await window.wait { window.views(NSProgressIndicator.self).contains { $0.controlSize == .small } }
  }
}
