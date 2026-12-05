import SwiftUI

/// The app's entry point: Settings and the menu commands. Folder windows belong to `AppDelegate`.
@main
struct ViewmasterApp: App {

  // MARK: Internal

  var body: some Scene {
    Settings {
      SettingsView()
    }
    .commands {
      CommandGroup(replacing: .newItem) {
        Button("Open…") {
          appDelegate.chooseFolders()
        }
        .keyboardShortcut("o")

        Menu("Open Recent") {
          ForEach(appDelegate.recentFolders.folders, id: \.self) { folder in
            Button(folder.lastPathComponent) {
              appDelegate.open(folder)
            }
          }

          Divider()

          Button("Clear Menu") {
            appDelegate.recentFolders.clear()
          }
          .disabled(appDelegate.recentFolders.folders.isEmpty)
        }
      }

      SidebarCommands()
    }
  }

  // MARK: Private

  @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

}
