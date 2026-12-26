import SwiftUI

/// The Go menu's Back and Forward, acting on the folder window in front (spec 006, FR-009).
struct TrailItems: View {

  // MARK: Internal

  let frontWindow: FrontFolderWindow

  var body: some View {
    Button("Back") { navigator?.go(.back) }
      .keyboardShortcut("[")
      .disabled(navigator?.canGo(.back) != true)

    Button("Forward") { navigator?.go(.forward) }
      .keyboardShortcut("]")
      .disabled(navigator?.canGo(.forward) != true)
  }

  // MARK: Private

  private var navigator: PageNavigator? {
    frontWindow.model?.navigator
  }

}
