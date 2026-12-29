import AppKit
import Foundation
import Testing
import ViewmasterCore
@testable import ViewmasterApp

// MARK: - PaneMessageViewSpec

@Suite(.oneAtATime)
@MainActor
struct PaneMessageViewSpec {

  // MARK: Internal

  @Test
  func `a file it can't show has no preview`() async throws {
    let window = try await TestWindow(files: ["note.md": "# Note", "archive.zip": "zip"])
    window.ask(for: "archive.zip")
    try await window.waitToSay("No preview available")
  }

  @Test
  func `an empty file says so`() async throws {
    let window = try await TestWindow(files: ["note.md": "# Note", "empty.md": ""])
    window.ask(for: "empty.md")
    try await window.waitToSay(headline(.empty, "empty.md"))
  }

  @Test
  func `a file that's gone says so`() async throws {
    let window = try await TestWindow()
    window.ask(for: "gone.md")
    try await window.waitToSay(headline(.missing, "gone.md"))
  }

  @Test
  func `a folder with no README says what's in it`() async throws {
    let window = try await TestWindow()
    window.model.navigator.didOpen(window.folder)
    try await window.waitToSay("0 folders, 1 file")
  }

  @Test
  func `an empty window says how to open a folder`() async throws {
    try await TestApp.run()
    let mac = TestSurroundings()
    let app = mac.launch()
    try #require(mac.dialogs.first).answer([])
    let empty = try #require(mac.controllers.first?.window)
    try await Wait.until { empty.spokenTexts.contains("No folder open") }
    withExtendedLifetime(app) { }
  }

  // MARK: Private

  private func headline(_ kind: PaneProblem.Kind, _ name: String) -> String {
    PaneProblem(itemName: name, kind: kind).headline
  }

}

extension TestWindow {
  /// Asks for something that isn't a page.
  fileprivate func ask(for name: String) {
    model.navigator.didAsk(for: folder.appending(path: name), start: .top)
  }

  fileprivate func waitToSay(_ text: String) async throws {
    do {
      try await wait { window.spokenTexts.contains(text) }
    } catch {
      let shown = model.selectedItem?.url.lastPathComponent ?? "nothing"
      let desktop = window.isOnActiveSpace ? "this desktop" : "another desktop"
      Issue.record("With \(shown) selected, the window, on \(desktop), says \(window.spokenTexts), not “\(text)”.")
    }
  }
}
