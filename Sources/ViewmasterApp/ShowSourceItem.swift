import SwiftUI

/// View > Show Source, acting on the folder window in front: the text behind a note or a picture, and
/// back, with Safari's shortcut (spec 007, FR-016).
struct ShowSourceItem: View {

  // MARK: Internal

  let frontWindow: FrontFolderWindow

  var body: some View {
    Button(model?.isShowingSource == true ? "Hide Source" : "Show Source") { model?.toggleSource() }
      .keyboardShortcut("u", modifiers: [.option, .command])
      .disabled(model?.canToggleSource != true)
  }

  // MARK: Private

  private var model: FolderWindowModel? {
    frontWindow.model
  }

}
