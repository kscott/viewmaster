import Foundation
import Testing
import ViewmasterCore
@testable import ViewmasterApp

/// The rest of the model is tested through the window, where he sees what it does.
@MainActor
struct FolderWindowModelSpec {

  // MARK: Internal

  @Test
  func `a remembered note that's gone says so once the folder is read`() async throws {
    let folder = try TestFolder()
    let model = try model(of: folder, selecting: "gone.md")
    try await Wait.until { model.content == .problem(PaneProblem(itemName: "gone.md", kind: .missing)) }
  }

  @Test
  func `it says so when the folder was read before the note was looked for`() async throws {
    let folder = try TestFolder()
    var model: FolderWindowModel?

    // Word of the folder being made would have the note looked for again, so that has to have passed.
    try await Task.sleep(for: .milliseconds(500))

    let loader = PaneLoader { work in
      while model?.tree?.contents(of: folder.url) == nil, !Task.isCancelled {
        await Task.yield()
      }

      return work()
    }

    model = try self.model(of: folder, selecting: "gone.md", loader: loader)
    try await Wait.until { model?.content == .problem(PaneProblem(itemName: "gone.md", kind: .missing)) }
  }

  @Test
  func `a remembered note whose folder is gone names the folder`() async throws {
    let folder = try TestFolder()
    let model = try model(of: folder, selecting: "Gone/note.md")
    try await Wait.until { model.content == .problem(PaneProblem(itemName: "Gone", kind: .missing)) }
  }

  // MARK: Private

  private func model(
    of folder: TestFolder,
    selecting name: String,
    loader: PaneLoader = PaneLoader(),
  ) throws -> FolderWindowModel {
    try FolderWindowModel(
      folder: folder.url,
      state: WindowState(selection: folder.file(name)),
      theme: .success(TestTheme.files()),
      finder: PageFinder(pasteboard: FindPasteboard(board: .withUniqueName())),
      loader: loader,
    )
  }

}
