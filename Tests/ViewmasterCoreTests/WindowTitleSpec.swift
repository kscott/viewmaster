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

    @Test
    func `a root spelled with a trailing slash still titles as its name`() {
      let slashed = URL(fileURLWithPath: "/Users/ken/Notes/", isDirectory: true)

      #expect(WindowTitle.text(root: slashed, selection: nil) == "Notes")
    }
  }

  struct InsideTheFolder {
    @Test
    func `a top-level file follows the folder's name`() {
      #expect(title("plan.md") == "Notes › plan.md")
    }

    @Test
    func `a file three folders deep names every folder down to it`() {
      #expect(title("work/projects/viewmaster/spec.md") == "Notes › work › projects › viewmaster › spec.md")
    }

    @Test
    func `a selected subfolder ends the title`() {
      #expect(title("work/projects") == "Notes › work › projects")
    }

    @Test
    func `names keep their extensions`() {
      #expect(title("v1.2/budget.csv") == "Notes › v1.2 › budget.csv")
    }

    @Test
    func `a selection gone from disk still titles as its path`() {
      let gone = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)

      let note = gone.appendingPathComponent("archive/old.md")

      #expect(WindowTitle.text(root: gone, selection: note) == "\(gone.lastPathComponent) › archive › old.md")
    }

    @Test
    func `a selection spelled with dot segments titles as where it is`() {
      #expect(title("work/../plan.md") == "Notes › plan.md")
    }

    @Test
    func `selecting the folder itself titles as its name`() {
      #expect(WindowTitle.text(root: root, selection: root) == "Notes")
    }
  }

  struct OutsideTheFolder {
    @Test
    func `a selection outside the folder titles as its own name`() {
      let elsewhere = URL(fileURLWithPath: "/Users/ken/Desktop/todo.md")

      #expect(WindowTitle.text(root: root, selection: elsewhere) == "todo.md")
    }

    @Test
    func `a sibling whose name starts with the folder's is outside it`() {
      let sibling = URL(fileURLWithPath: "/Users/ken/Notes-old/plan.md")

      #expect(WindowTitle.text(root: root, selection: sibling) == "plan.md")
    }
  }

  // MARK: Private

  private static let root = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)

  /// The title for a selection given relative to `root`.
  private static func title(_ relativePath: String) -> String {
    WindowTitle.text(root: root, selection: root.appendingPathComponent(relativePath))
  }

}
