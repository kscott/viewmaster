import Testing
@testable import ViewmasterCore

enum PrintSizeSpec {
  struct Scale {
    /// A 10-inch screen, 1440 points across, has 144 to the inch: twice a PDF's 72.
    @Test
    func `a screen with twice a PDF's points to the inch draws it at twice its points`() {
      #expect(PrintSize.scale(screenPoints: 1440, screenMillimeters: 254) == 2)
    }

    @Test(arguments: [(1440, 0), (1440, -5), (0, 254), (0, 0)])
    func `a screen that doesn't know its size draws it one for one`(points: Double, millimeters: Double) {
      #expect(PrintSize.scale(screenPoints: points, screenMillimeters: millimeters) == 1)
    }
  }
}
