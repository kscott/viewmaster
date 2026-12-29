import Foundation

extension UserDefaults {
  /// A name for settings only one test uses. It's a path, which keeps their file in the temporary folder: the
  /// Mac leaves an empty file in his own Preferences folder for any other name, even once they're removed.
  static func nameForTest() -> String {
    FileManager.default.temporaryDirectory.appending(path: "ViewmasterAppTests-\(UUID().uuidString)").path
  }
}
