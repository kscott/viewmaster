import Testing
@testable import ViewmasterApp

/// `viewmaster.css`, on the page it's written for.
@Suite(.oneAtATime)
struct ViewmasterCSSSpec {
  @MainActor
  struct TaskItems {

    // MARK: Internal

    @Test
    func `one has the Mac's own checkbox`() async throws {
      let window = try await TestWindow(files: ["note.md": "- [ ] Buy more"])
      try await window.waitForPage("getComputedStyle(document.querySelector('li input')).appearance", toBe: "auto")
    }

    /// The blank line makes both one list, with a paragraph in every item.
    @Test(arguments: ["- Film\n- [ ] Buy more", "- Film\n\n- [ ] Buy more"])
    func `one has its checkbox on the line of its text, before it`(note: String) async throws {
      let window = try await TestWindow(files: ["note.md": note])
      try await window.waitForPage(Self.checkboxPlace, toBe: "beside")
    }

    @Test(arguments: ["- Film\n- [ ] Buy more", "- Film\n\n- [ ] Buy more"])
    func `its text starts where a bullet's does`(note: String) async throws {
      let window = try await TestWindow(files: ["note.md": note])
      try await window.waitForPage(
        """
        ((bullet, task) => Math.abs(bullet - task) < 0.5 ? "in line" : `bullet's at ${bullet}, task's at ${task}`)\
        (\(Self.firstLine("document.querySelector('li p, li')")).left, \(Self.taskText).left)
        """,
        toBe: "in line",
      )
    }

    @Test
    func `one after a bulleted list is as far below it as another bullet would be`() async throws {
      let window = try await TestWindow(files: ["note.md": "- Film\n\n- Paper\n\n- [ ] Buy more"])
      try await window.waitForPage(
        """
        (([film, paper, task]) => Math.abs((task - paper) - (paper - film)) < 1 ? "even" : `${film}, ${paper}, ${task}`)\
        ([...document.querySelectorAll('li p')].map((text) => \(Self.firstLine("text")).top))
        """,
        toBe: "even",
      )
    }

    // MARK: Private

    /// Whether the checkbox's middle is within 2 points of the middle of its text's first line, and before it.
    private static let checkboxPlace = """
      ((box, text) => Math.abs((box.top + box.bottom) - (text.top + text.bottom)) < 4 && box.right <= text.left \
      ? "beside" : `checkbox at ${box.left}, ${box.top}; text at ${text.left}, ${text.top}`)\
      (document.querySelector('li input').getBoundingClientRect(), \(taskText))
      """

    /// The box around the first line of the first task's text, which has a paragraph only in a list with blank lines.
    private static let taskText = firstLine(
      "((box) => box.nextElementSibling ?? box.nextSibling)(document.querySelector('li input'))"
    )

    /// The box around the first line of the text in a node.
    private static func firstLine(_ node: String) -> String {
      "((range) => (range.selectNodeContents(\(node)), range.getClientRects()[0]))(document.createRange())"
    }

  }
}
