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
      // Where Mac apps put it: under About (FR-004).
      CommandGroup(after: .appInfo) {
        Button("Check for Updates…") {
          appDelegate.updates.checkForUpdates()
        }
        .disabled(!appDelegate.updates.canCheckForUpdates)
      }

      CommandGroup(replacing: .newItem) {
        Button("Open…") {
          appDelegate.showOpenDialog()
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

      FindCommands(frontWindow: appDelegate.frontWindow)

      // SwiftUI's SidebarCommands follows its own split views, not the window's
      // NSSplitViewController, so its title never changed. This one reads the front window.
      CommandGroup(replacing: .sidebar) {
        // Here, not in a group of their own: one placed before a replaced group never shows.
        PageSizeItems(frontWindow: appDelegate.frontWindow)

        Divider()

        ShowSourceItem(frontWindow: appDelegate.frontWindow)

        Divider()

        BottomBarItem(.path, defaults: appDelegate.defaults)
        BottomBarItem(.status, defaults: appDelegate.defaults)

        Button(appDelegate.frontWindow.isSidebarVisible == false ? "Show Sidebar" : "Hide Sidebar") {
          appDelegate.frontWindow.model?.toggleSidebar?()
        }
        .keyboardShortcut("s", modifiers: [.control, .command])
        .disabled(appDelegate.frontWindow.model == nil)

        HiddenItemsItem(frontWindow: appDelegate.frontWindow)
        ThumbnailsItem(frontWindow: appDelegate.frontWindow)
      }

      CommandMenu("Go") {
        TrailItems(frontWindow: appDelegate.frontWindow)
      }

      // No help book yet; an item that only says help isn't available is worse than none.
      // macOS keeps the Help menu and its search field.
      CommandGroup(replacing: .help) { }
    }
  }

  // MARK: Private

  @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

}
