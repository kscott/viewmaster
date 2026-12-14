import Testing
@testable import ViewmasterCore

enum ThemeColorSpec {
  struct Hex {
    @Test
    func `a hex color splits into red, green and blue from 0 to 1`() {
      #expect(RGBColor(hex: 0xFF_80_00) == RGBColor(red: 1, green: 128 / 255, blue: 0))
    }
  }
}
