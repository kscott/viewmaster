import AppKit
import SwiftUI

/// Settings (⌘,): the default folder that opens when nothing else says where to start (FR-004a).
struct SettingsView: View {

  // MARK: Internal

  /// Where the default folder's path is kept in the app's own settings, never the folder.
  static let defaultFolderKey = "defaultFolder"

  /// Shows the dialog and gives back the folder chosen; tests answer it themselves. In a sheet on
  /// Settings, the key window once its button is clicked, so only Settings waits for it (FR-016). With
  /// no key window, as when another app presses the button, it's modeless.
  var ask: (NSOpenPanel, @escaping @MainActor (URL) -> Void) -> Void = { panel, didChoose in
    let didRespond = { (response: NSApplication.ModalResponse) in
      if response == .OK, let folder = panel.url {
        didChoose(folder)
      }
    }

    if let window = NSApp.keyWindow {
      panel.beginSheetModal(for: window, completionHandler: didRespond)
    } else {
      panel.begin(completionHandler: didRespond)
    }
  }

  var body: some View {
    Form {
      LabeledContent("Default folder") {
        HStack {
          Text(defaultFolderPath.isEmpty ? "None" : (defaultFolderPath as NSString).abbreviatingWithTildeInPath)
            .lineLimit(1)
            .truncationMode(.middle)
            .help(defaultFolderPath)

          Button("Choose…", action: chooseDefaultFolder)

          if !defaultFolderPath.isEmpty {
            Button("Clear") { defaultFolderPath = "" }
          }
        }
      }
    }
    .formStyle(.grouped)
    .frame(width: 480)
    .fixedSize(horizontal: false, vertical: true)
  }

  // MARK: Private

  @AppStorage(Self.defaultFolderKey) private var defaultFolderPath = ""

  private func chooseDefaultFolder() {
    let panel = NSOpenPanel()
    panel.canChooseDirectories = true
    panel.canChooseFiles = false
    panel.prompt = "Choose"
    ask(panel) { defaultFolderPath = $0.path }
  }

}
