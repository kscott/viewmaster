import AppKit
import SwiftUI
import Testing
@testable import ViewmasterApp

// MARK: - BottomBarSpec

@MainActor
struct BottomBarSpec {
  /// Ken, 2027-01-01 (#144).
  @Test(arguments: [ColorScheme.light, .dark])
  func `a bar has a line along its top and nowhere else`(scheme: ColorScheme) throws {
    let bar = Color.clear
      .frame(width: 40)
      .bottomBar(isOverPage: false, theme: .github)
      .environment(\.colorScheme, scheme)

    let image = try NSBitmapImageRep(cgImage: #require(ImageRenderer(content: bar).cgImage))
    let drawnRows = (0..<image.pixelsHigh).filter { row in
      image.colorAt(x: image.pixelsWide / 2, y: row).map { $0.alphaComponent > 0 } == true
    }

    #expect(drawnRows == [0])
  }
}

// MARK: - ViewmasterAppSpec.Bars

extension ViewmasterAppSpec {

  @MainActor
  struct Bars {

    // MARK: Internal

    @Test(arguments: ["Path Bar", "Status Bar"])
    func `each bar hides alone, and shows again`(bar: String) async throws {
      let app = try await TestApp.showingNote()
      defer { showBars(in: app) }
      try await waitForBars(Self.both, in: app)
      try await app.choose("Hide \(bar)")
      try await waitForBars(Self.both.filter { $0 != bar }, in: app)
      try await app.choose("Show \(bar)")
      try await waitForBars(Self.both, in: app)
    }

    /// Ken, 2026-12-27 (#126).
    @Test
    func `finding shows a hidden status bar, and closing the find bar hides it again`() async throws {
      let app = try await TestApp.showingNote()
      defer { showBars(in: app) }
      try await app.choose("Hide Status Bar")
      try await waitForBars(["Path Bar"], in: app)
      try app.model.finder.open()
      try await waitForBars(Self.both, in: app)
      try app.model.finder.close()
      try await waitForBars(["Path Bar"], in: app)
    }

    // MARK: Private

    private static let both = ["Status Bar", "Path Bar"]

    private func waitForBars(
      _ bars: [String],
      in app: TestApp,
      sourceLocation: SourceLocation = #_sourceLocation,
    ) async throws {
      let window = try app.window
      let problem = { "The window shows \(window.barsInSight), not \(bars)." }
      try await Wait.until(sourceLocation: sourceLocation, problem: problem) { window.barsInSight == bars }
    }

    /// The app's tests share it, so one that fails halfway can't leave a bar hidden for the next.
    private func showBars(in app: TestApp) {
      for bar in [BottomBar.path, .status] {
        app.mac.defaults.removeObject(forKey: bar.visibleKey)
      }
    }

  }

}
