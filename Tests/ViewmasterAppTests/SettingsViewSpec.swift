import AppKit
import SwiftUI
import Testing
@testable import ViewmasterApp

@Suite(.oneAtATime)
@MainActor
struct SettingsViewSpec {

  // MARK: Lifecycle

  init() async throws {
    defaults = try #require(UserDefaults(suiteName: name))
    try await TestApp.run()
  }

  // MARK: Internal

  @Test
  func `with no default folder it says None`() async throws {
    let window = settings()
    try await Wait.until { window.spokenTexts.contains("None") }
  }

  @Test
  func `the folder chosen becomes the default`() async throws {
    let window = settings { _, didChoose in didChoose(URL(filePath: "/Library/Fonts")) }
    try await Wait.until { window.pressButton("Choose…") }
    try await Wait.until { defaults.string(forKey: SettingsView.defaultFolderKey) == "/Library/Fonts" }
  }

  @Test
  func `only a folder can be chosen`() async throws {
    var panel: NSOpenPanel?
    let window = settings { asked, _ in panel = asked }
    try await Wait.until { window.pressButton("Choose…") }
    try await Wait.until { panel != nil }
    #expect(panel.map { [$0.canChooseFiles, $0.canChooseDirectories] } == [false, true])
  }

  @Test
  func `Clear goes back to none`() async throws {
    defaults.set("/Library/Fonts", forKey: SettingsView.defaultFolderKey)
    let window = settings()
    try await Wait.until { window.pressButton("Clear") }
    try await Wait.until { window.spokenTexts.contains("None") }
  }

  // MARK: Private

  private let name = "SettingsViewSpec-\(UUID().uuidString)"
  private let defaults: UserDefaults

  /// Settings in an invisible window, with settings of its own.
  private func settings(
    ask: @escaping (NSOpenPanel, @escaping @MainActor (URL) -> Void) -> Void = { _, _ in }
  ) -> NSWindow {
    let view = SettingsView(ask: ask).defaultAppStorage(defaults)
    let window = NSWindow(contentViewController: NSHostingController(rootView: view))
    window.isReleasedWhenClosed = false
    window.alphaValue = 0
    window.orderBack(nil)
    return window
  }

}
