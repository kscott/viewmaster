import Testing
@testable import ViewmasterCore

enum RenderLimitsSpec {
  struct Standard {
    /// Coloring that finishes at once has to cost far less than the time it's allowed.
    @Test
    func `text colored as it loads is well inside the time coloring may take`() {
      let limits = RenderLimits.standard

      #expect(Double(limits.charactersColoredAtOnce) * limits.secondsPerPiece < limits.secondsToColor / 10)
    }

    @Test
    func `a note stops being a page long before a file is too big to show`() {
      #expect(RenderLimits.standard.noteBytes < RenderLimits.standard.fileBytes)
    }
  }
}
