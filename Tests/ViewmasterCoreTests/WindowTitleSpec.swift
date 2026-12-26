import Foundation
import Testing
@testable import ViewmasterCore

enum WindowTitleSpec {

  // MARK: Internal

  struct NothingSelected {
    @Test
    func `with nothing selected the title is the folder's name`() {
      #expect(WindowTitle.text(root: root, selection: nil) == "Notes")
    }
  }

  struct InsideTheFolder {
    @Test
    func `a file deep in the folder titles as its name alone, extension and all`() {
      let spec = root.appendingPathComponent("work/projects/spec.md")

      #expect(WindowTitle.text(root: root, selection: spec) == "spec.md")
    }

    @Test
    func `a selected subfolder titles as its name`() {
      let projects = root.appendingPathComponent("work/projects", isDirectory: true)

      #expect(WindowTitle.text(root: root, selection: projects) == "projects")
    }
  }

  // MARK: Private

  private static let root = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)

}
