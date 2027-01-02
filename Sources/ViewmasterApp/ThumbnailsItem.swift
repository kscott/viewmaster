import SwiftUI
import ViewmasterCore

/// View > Show Thumbnails, acting on the folder window in front: a strip of page thumbnails beside a PDF, with
/// Preview's shortcut (spec 012, FR-008).
struct ThumbnailsItem: View {

  // MARK: Internal

  let frontWindow: FrontFolderWindow

  var body: some View {
    Button(model?.state.showsThumbnails == true ? "Hide Thumbnails" : "Show Thumbnails") {
      model?.toggleThumbnails()
    }
    .keyboardShortcut("2", modifiers: [.command, .option])
    .disabled(model?.page?.drawing != .pdf)
  }

  // MARK: Private

  private var model: FolderWindowModel? {
    frontWindow.model
  }

}
