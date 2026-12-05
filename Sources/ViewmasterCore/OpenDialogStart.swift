import Foundation

/// Decides where File > Open… starts: the default folder, else home, like Ken's new Finder windows.
public enum OpenDialogStart {
  public static func folder(defaultFolder: URL?, defaultFolderExists: Bool, home: URL) -> URL {
    if let defaultFolder, defaultFolderExists {
      defaultFolder
    } else {
      home
    }
  }
}
