import AppKit
import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
@MainActor
struct PasswordViewSpec {

  // MARK: Internal

  @Test
  func `a PDF with a password asks for it in the window`() async throws {
    let pane = try await asking()
    #expect(!pane.window.views(NSSecureTextField.self).isEmpty)
  }

  @Test
  func `the password opens it`() async throws {
    let pane = try await asking()
    try enter("swordfish", in: pane)
    try await pane.waitToShow("bill.pdf")
    #expect(try pane.viewer.document?.pageCount == 2)
  }

  @Test
  func `a wrong one asks again, with the field empty`() async throws {
    let pane = try await asking()
    try enter("herring", in: pane)
    try await pane.wait { pane.model.content == .locked(name: "bill.pdf", wasWrong: true) }
    try await pane.wait { pane.window.views(NSSecureTextField.self).first?.stringValue.isEmpty == true }
  }

  @Test
  func `going back to it doesn't ask twice`() async throws {
    let pane = try await asking()
    try enter("swordfish", in: pane)
    try await pane.waitToShow("bill.pdf")
    try await pane.select("note.md")
    try await pane.select("bill.pdf")
    #expect(try pane.viewer.document?.pageCount == 2)
  }

  @Test
  func `find looks inside it`() async throws {
    let pane = try await asking()
    try enter("swordfish", in: pane)
    try await pane.waitToShow("bill.pdf")
    try await pane.find("Two", expecting: "1 of 1")
  }

  @Test
  func `a wrong password is forgotten once he goes elsewhere`() async throws {
    let pane = try await asking()
    try enter("herring", in: pane)
    try await pane.wait { pane.model.content == .locked(name: "bill.pdf", wasWrong: true) }
    try await pane.select("note.md")
    pane.model.navigator.didAsk(for: pane.folder.file("bill.pdf"), start: .top)
    try await pane.wait { pane.model.content == .locked(name: "bill.pdf", wasWrong: false) }
  }

  // MARK: Private

  /// A pane that has gone from a note to a PDF with a password.
  private func asking() async throws -> QuietPane {
    let data = try SamplePDF.data(pages: ["One", "Two"], password: "swordfish")
    let pane = try await QuietPane(files: ["note.md": "# Note"])
    try data.write(to: pane.folder.file("bill.pdf"))
    pane.model.navigator.didAsk(for: pane.folder.file("bill.pdf"), start: .top)
    try await pane.wait { !pane.window.views(NSSecureTextField.self).isEmpty }
    return pane
  }

  private func enter(_ password: String, in pane: QuietPane) throws {
    let field = try #require(pane.window.views(NSSecureTextField.self).first)
    pane.window.makeFirstResponder(field)
    let editor = try #require(field.currentEditor() as? NSTextView)
    editor.insertText(password, replacementRange: editor.selectedRange())
    editor.doCommand(by: #selector(NSResponder.insertNewline(_:)))
  }

}
