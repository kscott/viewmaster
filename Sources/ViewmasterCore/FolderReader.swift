import Foundation

// MARK: - FolderReader

/// Reads folders and text files from disk: the one place Core touches the file system.
public struct FolderReader: Sendable {

  // MARK: Lifecycle

  public init() { }

  // MARK: Public

  /// Every item in `folder`, hidden ones included; deciding what to show is `FolderListing`'s job.
  /// A symlinked folder is listed through its target, with items still located under the link.
  public func entries(in folder: URL) throws(FolderReadError) -> [FolderEntry] {
    let names: [String]
    do {
      names = try FileManager.default.contentsOfDirectory(atPath: resolvedURL(of: folder).path)
    } catch {
      throw Self.readError(for: folder, error)
    }

    return names.map { Self.entry(for: folder.appendingPathComponent($0)) }
  }

  /// The file's contents as UTF-8 text.
  public func text(of file: URL) throws(FolderReadError) -> String {
    let data: Data
    do {
      data = try Data(contentsOf: file)
    } catch {
      throw Self.readError(for: file, error)
    }

    guard let text = String(data: data, encoding: .utf8) else {
      throw FolderReadError(itemName: file.lastPathComponent, cause: .notText)
    }

    return text
  }

  /// `url` with symlinks followed, for telling whether two paths are the same folder.
  public func resolvedURL(of url: URL) -> URL {
    url.resolvingSymlinksInPath()
  }

  /// `url` as the file system spells it in change events: symlinks followed and `/private`
  /// kept. A path that doesn't exist comes back as it was given.
  public func canonicalURL(of url: URL) -> URL {
    guard let real = realpath(url.path, nil) else {
      return url
    }

    defer { free(real) }
    return URL(fileURLWithPath: String(cString: real), isDirectory: url.hasDirectoryPath)
  }

  // MARK: Private

  private static func entry(for url: URL) -> FolderEntry {
    let resolved = url.resolvingSymlinksInPath()
    let isFolder = (try? resolved.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
    let isLink = (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]))?.isSymbolicLink ?? false
    return FolderEntry(url: url, isFolder: isFolder, resolvedURL: resolved, isLink: isLink)
  }

  private static func readError(for url: URL, _ error: any Error) -> FolderReadError {
    FolderReadError(itemName: url.lastPathComponent, cause: cause(of: error))
  }

  private static func cause(of error: any Error) -> FolderReadError.Cause {
    let cocoa = error as NSError
    switch (cocoa.domain, cocoa.code) {
    case (NSCocoaErrorDomain, NSFileReadNoPermissionError):
      return .permissionDenied
    case (NSCocoaErrorDomain, NSFileReadNoSuchFileError),
         (NSCocoaErrorDomain, NSFileNoSuchFileError):
      return .missing
    default:
      return .other(description: cocoa.localizedDescription)
    }
  }

}

// MARK: - FolderReadError

/// Why `FolderReader` couldn't read an item.
public struct FolderReadError: Error, Equatable, Sendable {

  public enum Cause: Equatable, Sendable {
    case missing
    case permissionDenied
    case notText
    case other(description: String)
  }

  public let itemName: String
  public let cause: Cause

  /// In words for the window.
  public var reason: String {
    switch cause {
    case .missing: "It’s no longer there."
    case .permissionDenied: "Permission denied."
    case .notText: "It isn’t UTF-8 text."
    case .other(let description): description
    }
  }

}
