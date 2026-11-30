import Foundation

/// Reads folders and text files from disk: the one place Core touches the file system.
public struct FolderReader: Sendable {

  // MARK: Lifecycle

  public init() { }

  // MARK: Public

  /// Why an item couldn't be read, in words for the window.
  public struct ReadError: Error, Equatable, Sendable {
    public let itemName: String
    public let reason: String
  }

  /// Every item in `folder`, hidden ones included; deciding what to show is `FolderListing`'s job.
  public func entries(in folder: URL) throws(ReadError) -> [FolderEntry] {
    let urls: [URL]
    do {
      urls = try FileManager.default.contentsOfDirectory(
        at: folder,
        includingPropertiesForKeys: [.isDirectoryKey],
        options: [],
      )
    } catch {
      throw Self.readError(for: folder, error)
    }

    return urls.map(Self.entry(for:))
  }

  /// The file's contents as UTF-8 text.
  public func text(of file: URL) throws(ReadError) -> String {
    let data: Data
    do {
      data = try Data(contentsOf: file)
    } catch {
      throw Self.readError(for: file, error)
    }

    guard let text = String(data: data, encoding: .utf8) else {
      throw ReadError(itemName: file.lastPathComponent, reason: "It isn't UTF-8 text.")
    }

    return text
  }

  // MARK: Private

  private static func entry(for url: URL) -> FolderEntry {
    let resolved = url.resolvingSymlinksInPath()
    let isFolder = (try? resolved.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
    return FolderEntry(url: url, isFolder: isFolder, resolvedURL: resolved)
  }

  private static func readError(for url: URL, _ error: any Error) -> ReadError {
    ReadError(itemName: url.lastPathComponent, reason: reason(for: error))
  }

  private static func reason(for error: any Error) -> String {
    let cocoa = error as NSError
    switch (cocoa.domain, cocoa.code) {
    case (NSCocoaErrorDomain, NSFileReadNoPermissionError):
      return "Permission denied."
    case (NSCocoaErrorDomain, NSFileReadNoSuchFileError),
         (NSCocoaErrorDomain, NSFileNoSuchFileError):
      return "It's no longer there."
    default:
      return cocoa.localizedDescription
    }
  }

}
