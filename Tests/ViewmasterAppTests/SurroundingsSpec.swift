import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

// MARK: - SurroundingsSpec

/// The app's own ways of reaching the Mac, with a dialog, an alert and a window that record what's asked
/// of them instead of coming up on his screen.
@Suite(.oneAtATime)
@MainActor
struct SurroundingsSpec {

  @Test
  func `what's chosen in the Open dialog is given back`() {
    var chosen = [URL]()
    Surroundings().ask(AnsweredPanel(.OK)) { chosen = $0 }
    #expect(chosen == [AnsweredPanel.choice])
  }

  @Test
  func `a cancelled Open dialog gives nothing back`() {
    var chosen: [URL]?
    Surroundings().ask(AnsweredPanel(.cancel)) { chosen = $0 }
    #expect(chosen == [])
  }

  @Test
  func `a warning waits to be answered`() {
    let alert = AnsweredAlert()
    Surroundings().warn(alert)
    #expect(alert.isAnswered)
  }

  @Test
  func `showing a window puts it on the screen`() {
    let controller = RecordingController()
    Surroundings().show(controller)
    #expect(controller.isAsked)
  }

  @Test
  func `a window he isn't using isn't in front`() {
    #expect(!Surroundings().isInFront(NSWindow()))
  }

  @Test
  func `without the app's own files there's no theme, and it says so`() {
    #expect(throws: PaneProblem.self) { try Surroundings().theme().get() }
  }

  @Test
  func `a default folder chosen in Settings is given back`() {
    var chosen: URL?
    SettingsView().ask(AnsweredPanel(.OK)) { chosen = $0 }
    #expect(chosen == AnsweredPanel.choice)
  }

}

// MARK: - AnsweredPanel

private final class AnsweredPanel: NSOpenPanel {

  // MARK: Lifecycle

  convenience init(_ answer: NSApplication.ModalResponse) {
    self.init()
    self.answer = answer
  }

  // MARK: Internal

  static let choice = URL(filePath: "/Library/Fonts")

  override var urls: [URL] {
    [Self.choice]
  }

  override var url: URL? {
    Self.choice
  }

  override func begin(completionHandler: @escaping (NSApplication.ModalResponse) -> Void) {
    completionHandler(answer)
  }

  override func beginSheetModal(for _: NSWindow, completionHandler: @escaping (NSApplication.ModalResponse) -> Void) {
    completionHandler(answer)
  }

  // MARK: Private

  private var answer = NSApplication.ModalResponse.cancel

}

// MARK: - AnsweredAlert

private final class AnsweredAlert: NSAlert {
  private(set) var isAnswered = false

  override func runModal() -> NSApplication.ModalResponse {
    isAnswered = true
    return .alertFirstButtonReturn
  }
}

// MARK: - RecordingController

private final class RecordingController: NSWindowController {
  private(set) var isAsked = false

  override func showWindow(_: Any?) {
    isAsked = true
  }
}
