import SwiftUI
import ViewmasterCore

/// The View menu's size items, for the page's text or its picture, acting on the folder window in front
/// (spec 005, FR-001, FR-007; spec 008, FR-006).
///
/// A `+` shortcut answers to ⌘= as well, so ⌘+ works without Shift (research).
struct PageSizeItems: View {

  // MARK: Internal

  let frontWindow: FrontFolderWindow

  var body: some View {
    item(.actualSize, shortcut: "0")
    item(.step(.bigger), shortcut: "+")
    item(.step(.smaller), shortcut: "-")
    item(.zoomToFit, shortcut: "9")
  }

  // MARK: Private

  private var model: FolderWindowModel? {
    frontWindow.model
  }

  private func item(_ command: SizeCommand, shortcut: KeyEquivalent) -> some View {
    Button(command.title(for: model?.sizing)) { model?.resize(command) }
      .keyboardShortcut(shortcut)
      .disabled(model?.canResize(command) != true)
  }

}
