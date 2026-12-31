import SwiftUI

/// View > Show Hidden Files, acting on the folder window in front: lists the items whose names start with
/// a dot, and leaves them out again, with Finder's shortcut (spec 010, FR-002, FR-003).
struct HiddenItemsItem: View {

  // MARK: Internal

  let frontWindow: FrontFolderWindow

  var body: some View {
    Button(model?.state.showsHiddenItems == true ? "Hide Hidden Files" : "Show Hidden Files") {
      model?.toggleHiddenItems()
    }
    .keyboardShortcut(".", modifiers: [.command, .shift])
    .disabled(model?.folder == nil)
  }

  // MARK: Private

  private var model: FolderWindowModel? {
    frontWindow.model
  }

}
