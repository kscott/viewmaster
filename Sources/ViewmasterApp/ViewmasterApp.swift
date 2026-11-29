import SwiftUI

/// The app's entry point: declares Viewmaster's windows.
@main
struct ViewmasterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

/// Placeholder window: sidebar, document, Inspector. Real content arrives one issue at a time.
struct ContentView: View {
    var body: some View {
        NavigationSplitView {
            Text("Folder")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } detail: {
            Text("Viewmaster")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 700, minHeight: 450)
    }
}
