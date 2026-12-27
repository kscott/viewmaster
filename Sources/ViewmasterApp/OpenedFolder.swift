import Foundation
import Observation
import ViewmasterCore

/// A window's opened folder as read so far: reads its folders in the background, one batch at a time, and
/// watches the disk for changes to them.
@MainActor
@Observable
final class OpenedFolder {

  // MARK: Lifecycle

  init(root: URL, reader: FolderReader) {
    self.reader = reader
    tree = FolderTree(root: root)
  }

  // MARK: Internal

  /// What's been read.
  private(set) var tree: FolderTree

  /// How many reads have landed, so an answer made before the last one can be told.
  @ObservationIgnored private(set) var reads = 0

  /// Told when a read lands.
  @ObservationIgnored var didRead: (() -> Void)?

  /// Told which paths changed on disk.
  @ObservationIgnored var didChange: ((_ paths: [String]) -> Void)?

  var isReading: Bool {
    reading != nil
  }

  /// Starts watching the disk, until this folder is released.
  func watch() {
    let root = reader.canonicalURL(of: tree.root)
    watchedRoot = root

    watcher = FolderWatcher(folder: root) { [weak self] paths in
      self?.didChange?(paths)
    }
  }

  /// Marks the folders `paths` touches to be read again. Says whether `selection`, or what it shows, is
  /// affected.
  func note(_ paths: [String], selection: URL?) -> Bool {
    guard let watchedRoot else {
      return false
    }

    let changes = DiskChanges(paths: paths, watchedRoot: watchedRoot, tree: tree, selection: selection)
    stale += changes.foldersToReread
    return changes.isPaneAffected
  }

  /// Reads what changed on disk and `folders`, unless a read is under way; whoever hears it land asks
  /// again.
  func read(_ folders: [URL]) {
    let pending = stale + folders
    guard !isReading, !pending.isEmpty else {
      return
    }

    stale = []

    reading = Task { [tree, reader] in
      let read = await Self.reading(pending, into: tree, with: reader)
      reading = nil
      reads += 1
      self.tree = read
      didRead?()
    }
  }

  // MARK: Private

  private let reader: FolderReader

  /// The read under way, if any.
  @ObservationIgnored private var reading: Task<Void, Never>?

  @ObservationIgnored private var watcher: FolderWatcher?

  /// The folder as the watcher spells changed paths.
  @ObservationIgnored private var watchedRoot: URL?

  /// Folders changed on disk, waiting for the next read.
  @ObservationIgnored private var stale = [URL]()

  /// Reads `folders` into `tree` off the main thread.
  @concurrent
  private nonisolated static func reading(
    _ folders: [URL],
    into tree: FolderTree,
    with reader: FolderReader,
  ) async -> FolderTree {
    folders.reduce(tree) { $0.loading($1, with: reader) }
  }

}
