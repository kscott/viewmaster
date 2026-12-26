import SwiftUI

/// The View menu's text size items, acting on the folder window in front (spec 005, FR-001, FR-007).
///
/// A `+` shortcut answers to ⌘= as well, so ⌘+ works without Shift (research).
struct TextSizeItems: View {

  // MARK: Internal

  let frontWindow: FrontFolderWindow

  var body: some View {
    Button("Actual Size") { model?.resetTextSize() }
      .keyboardShortcut("0")
      .disabled(model?.canResetTextSize != true)

    Button("Make Text Bigger") { model?.changeTextSize(.bigger) }
      .keyboardShortcut("+")
      .disabled(model?.canChangeTextSize(.bigger) != true)

    Button("Make Text Smaller") { model?.changeTextSize(.smaller) }
      .keyboardShortcut("-")
      .disabled(model?.canChangeTextSize(.smaller) != true)
  }

  // MARK: Private

  private var model: FolderWindowModel? {
    frontWindow.model
  }

}
