import Foundation
import ViewmasterCore
@testable import ViewmasterApp

/// The app's own theme, or the marked copy that `scripts/coverage` made of it.
@MainActor
enum TestTheme {
  static func files() throws(PaneProblem) -> ThemeFiles {
    if let marked = PageCoverage.theme {
      return try ThemeFiles(theme: .github, directory: marked)
    }

    // Core's resources sit beside the test bundle.
    let products = Bundle(for: FolderWindowController.self).bundleURL.deletingLastPathComponent()
    return try ThemeFiles(theme: .github, resources: products)
  }
}
