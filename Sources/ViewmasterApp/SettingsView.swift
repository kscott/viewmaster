import AppKit
import SwiftUI

/// Settings (⌘,): the default folder that opens when nothing else says where to start (FR-004a).
struct SettingsView: View {

  // MARK: Internal

  /// Where the default folder's path is kept in the app's own settings, never the folder.
  static let defaultFolderKey = "defaultFolder"

  var body: some View {
    Form {
      LabeledContent("Default folder") {
        HStack {
          Text(defaultFolderPath.isEmpty ? "None" : (defaultFolderPath as NSString).abbreviatingWithTildeInPath)
            .foregroundStyle(defaultFolderPath.isEmpty ? .secondary : .primary)

          Button("Choose…", action: chooseDefaultFolder)

          if !defaultFolderPath.isEmpty {
            Button("Clear") { defaultFolderPath = "" }
          }
        }
      }
    }
    .padding(20)
    .frame(width: 480)
  }

  // MARK: Private

  @AppStorage(Self.defaultFolderKey) private var defaultFolderPath = ""

  private func chooseDefaultFolder() {
    let panel = NSOpenPanel()
    panel.canChooseDirectories = true
    panel.canChooseFiles = false
    panel.prompt = "Choose"

    if panel.runModal() == .OK, let folder = panel.url {
      defaultFolderPath = folder.path
    }
  }

}
