import AppKit
import Testing
import WebKit
@testable import ViewmasterApp

/// The messages are answered by the test and never shown.
@Suite(.oneAtATime)
struct PageDialogsSpec {

  // MARK: Internal

  @MainActor
  struct Messages {
    @Test
    func `a message says which page it's from`() async throws {
      let (pane, shown) = try await PageDialogsSpec.pane()
      try await pane.run("alert('Saved')")
      #expect(shown.alerts.map { [$0.messageText, $0.informativeText] } == [["“page.html” says:", "Saved"]])
    }

    @Test(arguments: [(NSApplication.ModalResponse.alertFirstButtonReturn, "true"), (.alertSecondButtonReturn, "false")])
    func `a question gets his answer`(response: NSApplication.ModalResponse, answer: String) async throws {
      let (pane, shown) = try await PageDialogsSpec.pane()
      shown.response = response
      #expect(try await pane.ask("confirm('Go on?')") == answer)
    }

    @Test
    func `a request for text gets what's in the field`() async throws {
      let (pane, _) = try await PageDialogsSpec.pane()
      #expect(try await pane.ask("prompt('Name?', 'Untitled')") == "Untitled")
    }

    @Test
    func `a request for text he cancels gets nothing`() async throws {
      let (pane, shown) = try await PageDialogsSpec.pane()
      shown.response = .alertSecondButtonReturn
      #expect(try await pane.ask("prompt('Name?', 'Untitled')") == "null")
    }

    @Test
    func `a very long message is cut short`() async throws {
      let (pane, shown) = try await PageDialogsSpec.pane()
      try await pane.run("alert('long '.repeat(10000))")
      #expect(shown.alerts.first?.informativeText.count == 1000)
    }
  }

  @MainActor
  struct Stopping {
    @Test
    func `only from the second message on can he stop them`() async throws {
      let (pane, shown) = try await PageDialogsSpec.pane()
      try await pane.run("alert(1); alert(2)")
      #expect(shown.alerts.map(\.showsSuppressionButton) == [false, true])
    }

    @Test
    func `once he's stopped them no more show`() async throws {
      let (pane, shown) = try await PageDialogsSpec.pane()
      shown.stops = true
      try await pane.run("alert(1); alert(2); alert(3)")
      #expect(shown.alerts.count == 2)
    }
  }

  @MainActor
  struct Refusals {
    /// WebKit doesn't offer the test's page a camera, so the app is asked here as WebKit would ask it.
    @Test(arguments: [WKMediaCaptureType.camera, .microphone, .cameraAndMicrophone])
    func `the app refuses the camera and the microphone when it's asked`(type: WKMediaCaptureType) async throws {
      let (pane, _) = try await PageDialogsSpec.pane()
      let frame = try await PageDialogsSpec.frame(of: pane)
      var decision: WKPermissionDecision?

      try pane.page.uiDelegate?.webView?(
        pane.page,
        requestMediaCapturePermissionFor: frame.securityOrigin,
        initiatedByFrame: frame,
        type: type,
        decisionHandler: { decision = $0 },
      )

      #expect(decision == .deny)
    }

    @Test
    @available(macOS 27, *)
    func `the app refuses his location when it's asked`() async throws {
      let (pane, _) = try await PageDialogsSpec.pane()
      let frame = try await PageDialogsSpec.frame(of: pane)
      var decision: WKPermissionDecision?

      try pane.page.uiDelegate?.webView?(
        pane.page,
        requestGeolocationPermissionFor: frame.securityOrigin,
        initiatedByFrame: frame,
        decisionHandler: { decision = $0 },
      )

      #expect(decision == .deny)
    }

    @Test
    func `a page gets neither the camera nor the microphone`() async throws {
      let (pane, _) = try await PageDialogsSpec.pane()
      let answer = try await pane.page.callAsyncJavaScript(
        "try { await navigator.mediaDevices.getUserMedia({ audio: true, video: true }); return 'given' } catch { return 'refused' }",
        contentWorld: .page,
      )

      #expect(answer as? String == "refused")
    }
  }

  // MARK: Private

  /// What was asked, and how to answer it.
  @MainActor
  private final class Shown {
    var alerts = [NSAlert]()
    var response = NSApplication.ModalResponse.alertFirstButtonReturn

    /// Whether he checks the box that stops messages, where there is one.
    var stops = false
  }

  /// Keeps the frame a message came from, which only WebKit can make.
  private final class FrameCatcher: NSObject, WKScriptMessageHandler {
    private(set) var frame: WKFrameInfo?

    func userContentController(_: WKUserContentController, didReceive message: WKScriptMessage) {
      frame = message.frameInfo
    }
  }

  @MainActor
  private static func frame(of pane: QuietPane) async throws -> WKFrameInfo {
    let catcher = FrameCatcher()
    try pane.page.configuration.userContentController.add(catcher, name: "frameCatcher")
    try await pane.run("window.webkit.messageHandlers.frameCatcher.postMessage(1)")
    try await pane.wait { catcher.frame != nil }
    return try #require(catcher.frame)
  }

  @MainActor
  private static func pane() async throws -> (QuietPane, Shown) {
    let pane = try await QuietPane(files: ["page.html": "<p>Page"])
    let shown = Shown()

    try #require(pane.page.uiDelegate as? PageDialogs).present = { alert, _, answer in
      shown.alerts.append(alert)

      if shown.stops, alert.showsSuppressionButton {
        alert.suppressionButton?.state = .on
      }

      answer(shown.response)
    }

    return (pane, shown)
  }

}
