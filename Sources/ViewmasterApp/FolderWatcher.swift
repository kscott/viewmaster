import CoreServices
import Foundation

// MARK: - FolderWatcher

/// Watches one folder tree with FSEvents and reports the paths that changed, on the main thread
/// (research R10). Stops when released.
final class FolderWatcher {

  // MARK: Lifecycle

  /// Nil if FSEvents won't watch `folder`. `folder` should be its canonical path, the spelling
  /// FSEvents reports changes in.
  init?(folder: URL, didChange: @escaping @MainActor ([String]) -> Void) {
    let handler = FolderWatcherHandler(didChange: didChange)
    var context = FSEventStreamContext(
      version: 0,
      info: Unmanaged.passUnretained(handler).toOpaque(),
      retain: nil,
      release: nil,
      copyDescription: nil,
    )

    let flags = kFSEventStreamCreateFlagUseCFTypes
      | kFSEventStreamCreateFlagFileEvents
      | kFSEventStreamCreateFlagWatchRoot
      | kFSEventStreamCreateFlagNoDefer

    guard
      let stream = FSEventStreamCreate(
        nil,
        Self.callback,
        &context,
        [folder.path] as CFArray,
        FSEventStreamEventId(kFSEventStreamEventIdSinceNow),
        Self.latency,
        FSEventStreamCreateFlags(flags),
      )
    else {
      return nil
    }

    self.handler = handler
    self.stream = stream
    FSEventStreamSetDispatchQueue(stream, .main)
    FSEventStreamStart(stream)
  }

  deinit {
    FSEventStreamStop(stream)
    FSEventStreamInvalidate(stream)
    FSEventStreamRelease(stream)
  }

  // MARK: Private

  /// Batches a burst of saves into one report; well inside the one second the spec allows.
  private static let latency: CFTimeInterval = 0.2

  /// Runs on the main queue, where the stream is scheduled.
  private static let callback: FSEventStreamCallback = { _, info, count, paths, _, _ in
    guard let info else { return }
    let handler = Unmanaged<FolderWatcherHandler>.fromOpaque(info).takeUnretainedValue()
    let changed = (unsafeBitCast(paths, to: NSArray.self) as? [String]) ?? []
    MainActor.assumeIsolated {
      handler.didChange(Array(changed.prefix(count)))
    }
  }

  /// Kept alive here; the stream holds only an unretained pointer to it.
  private let handler: FolderWatcherHandler
  private let stream: FSEventStreamRef

}

// MARK: - FolderWatcherHandler

/// What the stream's C callback reaches through its context pointer.
private final class FolderWatcherHandler: Sendable {

  // MARK: Lifecycle

  init(didChange: @escaping @MainActor ([String]) -> Void) {
    self.didChange = didChange
  }

  // MARK: Internal

  let didChange: @MainActor ([String]) -> Void

}
