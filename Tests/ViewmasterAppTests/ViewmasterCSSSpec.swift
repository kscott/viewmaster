import Testing
@testable import ViewmasterApp

/// `viewmaster.css`, on the page it's written for.
@Suite(.oneAtATime)
struct ViewmasterCSSSpec {
  @MainActor
  struct TaskItems {

    // MARK: Internal

    /// The blank line makes both one list, with a paragraph in every item.
    @Test
    func `one after a bulleted list has its checkbox beside its text`() async throws {
      let window = try await TestWindow(files: ["note.md": "- Film\n\n- [ ] Buy more"])
      try await window.waitForPage(Self.checkboxPlace, toBe: "beside")
    }

    @Test
    func `one after a bulleted list is as far below it as another bullet would be`() async throws {
      let window = try await TestWindow(files: ["note.md": "- Film\n\n- Paper\n\n- [ ] Buy more"])
      try await window.waitForPage(
        """
        (([film, paper, task]) => Math.abs((task - paper) - (paper - film)) < 1 ? "even" : `${film}, ${paper}, ${task}`)\
        ([...document.querySelectorAll('li p')].map((text) => \(Self.top("text"))))
        """,
        toBe: "even",
      )
    }

    // MARK: Private

    /// Whether the middle of the checkbox is within the height of the first line of its text, and before it.
    private static let checkboxPlace = """
      ((box, text) => box.top + box.height / 2 > text.top && box.top + box.height / 2 < text.bottom && box.right <= text.left \
      ? "beside" : `checkbox at ${box.left}, ${box.top}; text at ${text.left}, ${text.top}`)\
      (document.querySelector('li input').getBoundingClientRect(), \(firstLine("document.querySelector('li input + p')")))
      """

    private static func top(_ element: String) -> String {
      "\(firstLine(element)).top"
    }

    /// The box around the element's first line of text.
    private static func firstLine(_ element: String) -> String {
      "((range) => (range.selectNodeContents(\(element)), range.getClientRects()[0]))(document.createRange())"
    }

  }
}
