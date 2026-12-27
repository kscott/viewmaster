import AppKit
import Testing
@testable import ViewmasterApp

extension ViewmasterAppSpec {

  @MainActor
  struct Find {
    @Test
    func `Find… opens the find bar`() async throws {
      let app = try await TestApp.showingNote()
      try await app.choose("Find…")
      try await app.wait { try app.model.finder.isOpen }
    }

    @Test
    func `Find Next and Find Previous step through the matches`() async throws {
      let app = try await TestApp.showingNote()
      let finder = try app.model.finder
      finder.open()
      finder.didType("needle")
      try await app.wait { finder.label == "1 of 2" }
      try await app.choose("Find Next")
      try await app.wait { finder.label == "2 of 2" }
      try await app.choose("Find Previous")
      try await app.wait { finder.label == "1 of 2" }
    }

    @Test
    func `Use Selection for Find looks for what's selected`() async throws {
      let app = try await TestApp.showingNote()
      let finder = try app.model.finder
      try await app.openFind()
      try await app.selectHeading()
      try await app.choose("Use Selection for Find")
      try await app.wait { finder.text == "Note" }
    }

    @Test
    func `Jump to Selection scrolls back to it`() async throws {
      let app = try await TestApp.showingNote()
      try await app.selectHeading()
      let page = try #require(app.model.finder.script.page)
      _ = try await page.evaluateJavaScript("document.body.style.minHeight = '5000px'; scrollTo(0, 3000); true")
      try await app.choose("Jump to Selection")

      let start = ContinuousClock.now
      var isBack = false

      while !isBack {
        try #require(ContinuousClock.now - start < .seconds(20), "The page never went back.")
        isBack = try await page.evaluateJavaScript("scrollY < 1000") as? Bool ?? false
      }
    }
  }

}
