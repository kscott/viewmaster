import Foundation

/// The folder windows open now, in order, with what each remembers; stored in the app's own
/// settings so the same windows come back after ⌘Q (FR-004, research R8).
///
/// The app rebuilds it from its windows whenever one opens, changes or closes, so the windows
/// stay the only list; closing the last window stores an empty one.
public struct OpenFolders: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(windows: [Window] = []) {
    self.windows = windows
  }

  /// Read back from `stored`. Nothing stored, or data this version can't read, means no
  /// windows: the next launch goes to the default folder instead.
  public init(stored: Data?) {
    self = stored.flatMap { try? JSONDecoder().decode(Self.self, from: $0) } ?? Self()
  }

  // MARK: Public

  /// One open window: its folder and what it remembers.
  public struct Window: Codable, Equatable, Sendable {
    public init(folder: URL, state: WindowState) {
      self.folder = folder
      self.state = state
    }

    public var folder: URL
    public var state: WindowState
  }

  public var windows: [Window]

  public var folders: [URL] {
    windows.map(\.folder)
  }

  /// What to store. Encoding these values can only fail on a non-finite sidebar width; that
  /// stores nothing, and the next launch goes to the default folder.
  public var stored: Data {
    (try? JSONEncoder().encode(self)) ?? Data()
  }

  /// What `folder`'s window remembers; the first window's, if two show it. A fresh state if
  /// it isn't open.
  public func state(for folder: URL) -> WindowState {
    windows.first { $0.folder == folder }?.state ?? WindowState()
  }

}
