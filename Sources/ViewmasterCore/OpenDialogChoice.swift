import Foundation

/// Decides what the Open dialog lets Ken choose, folders and the files Viewmaster shows, and the
/// window each opens (#37).
public enum OpenDialogChoice {
  /// Nil for what Viewmaster can't show, which the dialog dims. A Finder alias is what it leads to.
  public static func window(for url: URL, reader: FolderReader) -> OpenFolders.Window? {
    [url, reader.aliasTarget(of: url)].lazy
      .compactMap(reader.facts(at:))
      .first { [.folder, .shown].contains($0.kind) }?
      .window
  }
}
