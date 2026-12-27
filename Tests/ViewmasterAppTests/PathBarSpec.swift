import AppKit
import Testing
@testable import ViewmasterApp

// MARK: - PathBarSpec

@Suite(.oneAtATime)
@MainActor
struct PathBarSpec {

  // MARK: Internal

  @Test
  func `a double-click on a folder shows it`() async throws {
    let window = try await TestWindow(files: ["Inside/deep.md": "# Deep"])
    try await window.doubleClickInPath("Inside")
    try await window.wait { window.model.shownItem?.lastPathComponent == "Inside" }
  }

  @Test
  func `a double-click on the file leaves it showing`() async throws {
    let window = try await TestWindow(files: ["Inside/deep.md": "# Deep"])
    try await window.doubleClickInPath("deep.md")
    #expect(window.model.shownItem?.lastPathComponent == "deep.md")
  }

}

extension TestWindow {
  fileprivate func doubleClickInPath(_ name: String) async throws {
    try await wait { views(NSPathControl.self).first?.pathItems.contains { $0.title == name } == true }
    let control = try #require(views(NSPathControl.self).first)
    let cell = try #require(control.cell as? NSPathCell)
    let part = try #require(cell.pathComponentCells.first { $0.title == name })
    let bounds = cell.rect(of: part, withFrame: control.bounds, in: control)
    let place = control.convert(NSPoint(x: bounds.midX, y: bounds.midY), to: nil)
    try NSApp.postEvent(mouse(.leftMouseUp, at: place, clicks: 2), atStart: true)
    try window.sendEvent(mouse(.leftMouseDown, at: place, clicks: 2))
  }
}
