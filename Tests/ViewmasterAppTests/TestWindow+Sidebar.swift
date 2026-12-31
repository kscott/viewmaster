import AppKit
import Testing
@testable import ViewmasterApp

/// The sidebar of a `TestWindow`.
extension TestWindow {

  // MARK: Internal

  var outline: SidebarOutlineView {
    get throws { try #require(views(SidebarOutlineView.self).first) }
  }

  /// The names in the sidebar, from the top.
  var rowNames: [String] {
    (try? outline).map { outline in (0..<outline.numberOfRows).map { name(ofRow: $0, in: outline) } } ?? []
  }

  /// The name of the row selected; nil for none.
  var selectedRow: String? {
    (try? outline).flatMap { $0.selectedRow < 0 ? nil : name(ofRow: $0.selectedRow, in: $0) }
  }

  func rowItem(_ name: String) throws -> Any? {
    try outline.item(atRow: #require(rowNames.firstIndex(of: name), "There's no “\(name)” in the sidebar."))
  }

  /// Clicks the row with this name, with the mouse, and waits until it's what's selected.
  func clickRow(_ name: String) async throws {
    try await pressRow(name)
    try await wait { model.selectedItem?.url.lastPathComponent == name }
  }

  /// Clicks the row with this name, with the mouse, whatever comes of it.
  func pressRow(_ name: String) async throws {
    try await wait { rowNames.contains(name) }
    let outline = try outline
    let row = try #require(rowNames.firstIndex(of: name))
    let bounds = outline.rect(ofRow: row)
    let place = outline.convert(NSPoint(x: bounds.midX, y: bounds.midY), to: nil)

    // In the window in use, the outline waits for the button to come up as soon as it goes down. It's
    // that window for the click alone: AppKit has to find the class it made when it's done with it.
    let own: AnyClass = try #require(object_getClass(window))
    object_setClass(window, ActiveWindow.self)
    defer { object_setClass(window, own) }

    try click(at: place)
  }

  /// Presses a key with the keyboard in the sidebar.
  func pressInSidebar(keyCode: UInt16) throws {
    try window.makeFirstResponder(outline)

    try window.sendEvent(#require(NSEvent.keyEvent(
      with: .keyDown,
      location: .zero,
      modifierFlags: [],
      timestamp: ProcessInfo.processInfo.systemUptime,
      windowNumber: window.windowNumber,
      context: nil,
      characters: "",
      charactersIgnoringModifiers: "",
      isARepeat: false,
      keyCode: keyCode,
    )))
  }

  // MARK: Private

  private func name(ofRow row: Int, in outline: NSOutlineView) -> String {
    texts(in: outline.view(atColumn: 0, row: row, makeIfNecessary: true)).first ?? ""
  }

  private func texts(in view: NSView?) -> [String] {
    guard let view else {
      return []
    }

    return ((view as? NSTextField).map { [$0.stringValue] } ?? []) + view.subviews.flatMap(texts)
  }

}
