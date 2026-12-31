import AppKit
import WebKit

/// Shows the message boxes a page asks for on the page's own window, and refuses it the camera, the
/// microphone, his location and windows of its own (spec 011).
@MainActor
final class PageDialogs: NSObject, WKUIDelegate {

  // MARK: Internal

  /// Told when a page wants a window of its own, which it never gets.
  var didAskForWindow: ((WKNavigationAction) -> Void)?

  /// Shows a message on the page's window, and says which button he chose.
  var present: (NSAlert, NSWindow, @escaping (NSApplication.ModalResponse) -> Void) -> Void = {
    $0.beginSheetModal(for: $1, completionHandler: $2)
  }

  /// Another page, or the same one loaded again, may show messages though the last one was stopped.
  func willLoadPage() {
    close()
    hasShownOne = false
    isStopped = false
  }

  /// Takes down the message showing, whose page is going. The page has to get an answer.
  func close() {
    if let sheet = alert?.window {
      sheet.sheetParent?.endSheet(sheet, returnCode: .cancel)
    }
  }

  func webView(
    _ webView: WKWebView,
    runJavaScriptAlertPanelWithMessage message: String,
    initiatedByFrame _: WKFrameInfo,
    completionHandler: @escaping @MainActor () -> Void,
  ) {
    show(message, in: webView) { _ in completionHandler() }
  }

  func webView(
    _ webView: WKWebView,
    runJavaScriptConfirmPanelWithMessage message: String,
    initiatedByFrame _: WKFrameInfo,
    completionHandler: @escaping @MainActor (Bool) -> Void,
  ) {
    show(message, canCancel: true, in: webView, completion: completionHandler)
  }

  func webView(
    _ webView: WKWebView,
    runJavaScriptTextInputPanelWithPrompt prompt: String,
    defaultText: String?,
    initiatedByFrame _: WKFrameInfo,
    completionHandler: @escaping @MainActor (String?) -> Void,
  ) {
    let field = NSTextField(string: defaultText ?? "")
    field.frame.size.width = Self.fieldWidth

    show(prompt, canCancel: true, field: field, in: webView) { isOK in
      completionHandler(isOK ? field.stringValue : nil)
    }
  }

  func webView(
    _: WKWebView,
    createWebViewWith _: WKWebViewConfiguration,
    for action: WKNavigationAction,
    windowFeatures _: WKWindowFeatures,
  ) -> WKWebView? {
    didAskForWindow?(action)
    return nil
  }

  func webView(
    _: WKWebView,
    requestMediaCapturePermissionFor _: WKSecurityOrigin,
    initiatedByFrame _: WKFrameInfo,
    type _: WKMediaCaptureType,
    decisionHandler: @escaping @MainActor (WKPermissionDecision) -> Void,
  ) {
    decisionHandler(.deny)
  }

  @available(macOS 27, *)
  func webView(
    _: WKWebView,
    requestGeolocationPermissionFor _: WKSecurityOrigin,
    initiatedByFrame _: WKFrameInfo,
    decisionHandler: @escaping @MainActor (WKPermissionDecision) -> Void,
  ) {
    decisionHandler(.deny)
  }

  // MARK: Private

  private static let fieldWidth = 228.0

  /// More than this would push the buttons off the screen.
  private static let longestMessage = 1000

  private var alert: NSAlert?
  private var hasShownOne = false

  /// He's had enough of this page's messages.
  private var isStopped = false

  /// `completion` gets whether he chose OK.
  private func show(
    _ message: String,
    canCancel: Bool = false,
    field: NSTextField? = nil,
    in webView: WKWebView,
    completion: @escaping @MainActor (Bool) -> Void,
  ) {
    guard !isStopped, let window = webView.window else {
      completion(false)
      return
    }

    let alert = NSAlert()
    alert.messageText = "“\(webView.url?.lastPathComponent ?? "")” says:"
    alert.informativeText = String(message.prefix(Self.longestMessage))
    alert.accessoryView = field
    alert.addButton(withTitle: "OK")

    if canCancel {
      alert.addButton(withTitle: "Cancel")
    }

    // From the second one on, so a page that keeps at it can be stopped.
    alert.showsSuppressionButton = hasShownOne
    alert.suppressionButton?.title = "Don’t show more messages from this page"
    hasShownOne = true

    self.alert = alert

    present(alert, window) { [weak self] response in
      self?.alert = nil
      self?.isStopped = alert.suppressionButton?.state == .on
      completion(response == .alertFirstButtonReturn)
    }

    if let field {
      alert.window.makeFirstResponder(field)
    }
  }

}
