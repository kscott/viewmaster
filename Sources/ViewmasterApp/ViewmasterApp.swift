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
      }

      SidebarCommands()
    }
  }

  // MARK: Private

  @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

}
