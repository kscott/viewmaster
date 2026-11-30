import Foundation

/// A fresh folder per test, removed when the test lets go of it, so suites run in parallel cleanly.
final class TemporaryFolder {

  // MARK: Lifecycle

  init() throws {
    url = FileManager.default.temporaryDirectory
      .appendingPathComponent("ViewmasterCoreTests-\(UUID().uuidString)", isDirectory: true)
      .resolvingSymlinksInPath()

    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
  }

  deinit {
    try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: url.path)
    try? FileManager.default.removeItem(at: url)
  }

  // MARK: Internal

  let url: URL

  @discardableResult
  func file(_ path: String, _ contents: String = "") throws -> URL {
    try data(path, Data(contents.utf8))
  }

  @discardableResult
  func data(_ path: String, _ data: Data) throws -> URL {
    let file = url.appendingPathComponent(path)
    try FileManager.default.createDirectory(
      at: file.deletingLastPathComponent(),
      withIntermediateDirectories: true,
    )

    try data.write(to: file)
    return file
  }

  @discardableResult
  func folder(_ path: String) throws -> URL {
    let folder = url.appendingPathComponent(path, isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder
  }

  @discardableResult
  func symlink(_ path: String, to destination: URL) throws -> URL {
    let link = url.appendingPathComponent(path)
    try FileManager.default.createSymbolicLink(at: link, withDestinationURL: destination)
    return link
  }

}
