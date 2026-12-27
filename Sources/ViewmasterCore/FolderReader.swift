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

  /// The file's bytes. One that's only in iCloud downloads first.
  public func data(of file: URL) throws(FolderReadError) -> Data {
    do {
      return try Data(contentsOf: file)
    } catch {
      throw Self.readError(for: file, error)
    }
  }

  /// The file's contents as UTF-8 text.
  public func text(of file: URL) throws(FolderReadError) -> String {
    guard let text = String(data: try data(of: file), encoding: .utf8) else {
      throw FolderReadError(itemName: file.lastPathComponent, cause: .notText)
    }

    return text
  }

  /// Something that's different once the file has been saved again: when that was, and its size.
  public func version(of file: URL) throws(FolderReadError) -> String {
    do {
      let values = try resolvedURL(of: file).resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
      let saved = values.contentModificationDate?.timeIntervalSinceReferenceDate ?? 0
      return "\(saved)-\(values.fileSize ?? 0)"
    } catch {
      throw Self.readError(for: file, error)
    }
  }

  /// The file's size in bytes, without reading it.
  public func size(of file: URL) throws(FolderReadError) -> Int {
    do {
      return try resolvedURL(of: file).resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
    } catch {
      throw Self.readError(for: file, error)
    }
  }

  /// Whether `file` starts as text does, with no zero byte. One that can't be read counts as text, so
  /// that reading it says why; so does one that's only in iCloud, rather than download it to ask.
  public func holdsText(_ file: URL) -> Bool {
    let values = try? file.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
    guard values?.ubiquitousItemDownloadingStatus != .notDownloaded, let handle = try? FileHandle(forReadingFrom: file) else {
      return true
    }

    defer { try? handle.close() }
    let start = try? handle.read(upToCount: Self.bytesThatTell)
    return start?.contains(0) != true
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

  /// The item at `url` as its folder would list it; nil when nothing is there.
  public func item(at url: URL) -> FolderItem? {
    guard FileManager.default.fileExists(atPath: url.path) else {
      return nil
    }

    return FolderItem(entry: Self.entry(for: url))
  }

  /// What following a link to `url` needs to know; nil when nothing is there, or a symlink there
  /// leads to nothing.
  public func facts(at url: URL) -> FileFacts? {
    guard let item = item(at: listedURL(of: url)) else {
      return nil
    }

    let target = aliasTarget(of: item.resolvedURL)
    let values = try? target.resourceValues(forKeys: [.contentTypeKey, .isPackageKey])

    return FileFacts(
      item: item,
      target: target,
      type: values?.contentType,
      isPackage: values?.isPackage,
      holdsText: item.kind != .file(.undetermined) || holdsText(item.resolvedURL),
      gitFolder: gitFolder(holding: item.url),
    )
  }

  /// The nearest folder above `url` that holds `.git`, which is a file in a worktree or a submodule.
  public func gitFolder(holding url: URL) -> URL? {
    let parent = url.deletingLastPathComponent()
    guard parent.pathComponents.count < url.pathComponents.count else {
      return nil
    }

    let isProject = FileManager.default.fileExists(atPath: parent.appendingPathComponent(".git").path)
    return isProject ? parent : gitFolder(holding: parent)
  }

  /// What a Finder alias at `url` leads to; `url` itself when it isn't one, or it leads to nothing.
  public func aliasTarget(of url: URL) -> URL {
    (try? URL(resolvingAliasFileAt: url, options: [.withoutUI, .withoutMounting])) ?? url
  }

  /// The names leading from `folder` down to `url`: none when they're the same, nil when `url` is
  /// outside it. Judged by the path as written, then by where both really are, so a folder opened
  /// through a symlink still holds its own notes.
  public func names(from folder: URL, to url: URL) -> [String]? {
    Self.names(from: listedURL(of: folder), to: listedURL(of: url))
      ?? Self.names(from: canonicalURL(of: folder), to: canonicalURL(of: url))
  }

  // MARK: Private

  /// How much of a file is looked at to tell whether it's text.
  private static let bytesThatTell = 8192

  private static func names(from folder: URL, to url: URL) -> [String]? {
    let above = folder.pathComponents
    let all = url.pathComponents
    return all.starts(with: above) ? Array(all.dropFirst(above.count)) : nil
  }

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

  /// `url` with every name spelled as it is on disk: the Mac finds `plan.md` by `Plan.md`, but the
  /// sidebar lists only the one.
  private func listedURL(of url: URL) -> URL {
    let top = URL(fileURLWithPath: "/", isDirectory: true)
    return url.standardizedFileURL.pathComponents.dropFirst().reduce(top) { folder, name in
      let item = folder.appendingPathComponent(name)
      let listedName = (try? item.resourceValues(forKeys: [.nameKey]))?.name
      return listedName.map { folder.appendingPathComponent($0) } ?? item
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
