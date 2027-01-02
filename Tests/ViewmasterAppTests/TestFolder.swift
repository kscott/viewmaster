import Foundation

/// A folder made for one test, with these files in it, removed when the test is done with it.
final class TestFolder {

  // MARK: Lifecycle

  init(
    named name: String = "Notes",
    files: KeyValuePairs<String, String> = ["note.md": "# Note"],
    pdfs: KeyValuePairs<String, Data> = [:],
  ) throws {
    home = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    url = home.appending(path: name, directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)

    // A name can have folders in it.
    for (name, text) in files {
      let folder = file(name).deletingLastPathComponent()
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      try Data(text.utf8).write(to: file(name))
    }

    for (name, data) in pdfs {
      try data.write(to: file(name))
    }
  }

  deinit {
    try? FileManager.default.removeItem(at: home)
  }

  // MARK: Internal

  let url: URL

  func file(_ name: String) -> URL {
    url.appending(path: name)
  }

  // MARK: Private

  private let home: URL

}
