import Testing
@testable import ViewmasterCore

enum ThemeColorSpec {
  struct Hex {
    @Test
    func `a hex color splits into red, green and blue from 0 to 1`() {
      #expect(RGBColor(hex: 0xFF_80_00) == RGBColor(red: 1, green: 128 / 255, blue: 0))
    }
  }

  struct Lightened {
    @Test
    func `a color lightened halfway is halfway to white`() {
      #expect(RGBColor(red: 0, green: 0.5, blue: 1).lightened(by: 0.5) == RGBColor(red: 0.5, green: 0.75, blue: 1))
    }
  }
}
