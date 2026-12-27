import Testing
@testable import ViewmasterApp

/// `find.js`, in the page it's written for.
@Suite(.oneAtATime)
struct FindJSSpec {

  @MainActor
  struct ManyMatches {
    @Test
    func `scrolling on marks the ones further down`() async throws {
      let note = Array(repeating: "needle", count: 6000).joined(separator: "\n\n")
      let window = try await TestWindow(files: ["note.md": note])
      try await window.find("needle")
      try await window.run("window.first = [...CSS.highlights.get('viewmaster-match')][0]; scrollTo(0, 1e7)")

      try await window.waitForPage(
        "[...CSS.highlights.get('viewmaster-match')][0].startContainer !== window.first.startContainer",
        toBe: "true",
      )
    }
  }

  @MainActor
  struct OutOfSight {

    // MARK: Internal

    @Test
    func `a match far along a code block is scrolled to`() async throws {
      let window = try await TestWindow(files: ["note.md": "```\n\(wide)\n```"])
      try await window.find("needle")
      try await window.waitForPage(Self.isInSight, toBe: "true")
    }

    @Test
    func `a match far along a line of a file is scrolled to`() async throws {
      let window = try await TestWindow(files: ["main.swift": wide])
      try await window.find("needle")
      try await window.waitForPage(Self.isInSight, toBe: "true")
    }

    // MARK: Private

    private static let isInSight = """
      (() => { const place = viewmasterFind.currentOnScreen()?.getBoundingClientRect(); \
      return place && place.left >= 0 && place.right <= innerWidth; })()
      """

    private let wide = String(repeating: "wide ", count: 400) + "needle"

  }

  @MainActor
  struct Changes {
    @Test
    func `text on two lines isn't one match`() async throws {
      let window = try await TestWindow(files: ["note.md": "nee  \ndle"])
      try await window.find("needle")
      #expect(window.finder.label == "Not found")
    }

    @Test
    func `text the page doesn't show isn't found`() async throws {
      let window = try await TestWindow(files: ["note.md": "Shown\n\n<div style=\"display: none\">needle</div>"])
      try await window.find("needle")
      #expect(window.finder.label == "Not found")
    }

    @Test
    func `a note saved again is searched again`() async throws {
      let window = try await TestWindow(files: ["note.md": "needle"])
      try await window.find("needle")
      let before = window.finder.label
      try window.save("needle needle", to: "note.md")
      try await window.wait { window.finder.label != before && !window.finder.label.isEmpty }
    }
  }

}
