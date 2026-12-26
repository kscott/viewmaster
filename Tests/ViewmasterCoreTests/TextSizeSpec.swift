import Foundation
import Testing
@testable import ViewmasterCore

enum TextSizeSpec {

  // MARK: Internal

  struct Choosing {
    @Test
    func `the normal size is the theme's own`() {
      #expect(TextSize.normal.percent == 100)
    }

    @Test
    func `a size that's a step is kept`() {
      #expect(TextSize(percent: 125).percent == 125)
    }

    @Test
    func `a size between steps takes the nearest`() {
      #expect(TextSize(percent: 160).percent == 150)
    }

    @Test(arguments: [0, -40, Int.min])
    func `a size below the smallest is the smallest`(percent: Int) {
      #expect(TextSize(percent: percent).percent == 50)
    }

    @Test(arguments: [201, 5000, Int.max])
    func `a size above the biggest is the biggest`(percent: Int) {
      #expect(TextSize(percent: percent).percent == 200)
    }

    @Test
    func `the theme's own size is normal`() {
      #expect(TextSize(percent: 100).isNormal)
    }

    @Test(arguments: [85, 115])
    func `any other size isn't normal`(percent: Int) {
      #expect(!TextSize(percent: percent).isNormal)
    }
  }

  struct Moving {
    @Test
    func `bigger goes up one step`() {
      #expect(TextSize.normal.moved(.bigger).percent == 115)
    }

    @Test
    func `smaller goes down one step`() {
      #expect(TextSize.normal.moved(.smaller).percent == 85)
    }

    @Test
    func `bigger and then smaller is back where it was`() {
      #expect(TextSize.normal.moved(.bigger).moved(.smaller) == .normal)
    }

    @Test
    func `text can reach twice its normal size`() {
      let sizes = sequence(first: TextSize.normal) { $0.canMove(.bigger) ? $0.moved(.bigger) : nil }

      #expect(sizes.contains { $0.percent >= 200 })
    }
  }

  struct AtAnEnd {
    @Test
    func `the biggest can't go bigger`() {
      #expect(!biggest.canMove(.bigger))
    }

    @Test
    func `the biggest can go smaller`() {
      #expect(biggest.canMove(.smaller))
    }

    @Test
    func `the smallest can't go smaller`() {
      #expect(!smallest.canMove(.smaller))
    }

    @Test
    func `the smallest can go bigger`() {
      #expect(smallest.canMove(.bigger))
    }

    @Test
    func `bigger leaves the biggest as it is`() {
      #expect(biggest.moved(.bigger) == biggest)
    }

    @Test
    func `smaller leaves the smallest as it is`() {
      #expect(smallest.moved(.smaller) == smallest)
    }
  }

  struct Storing {
    @Test
    func `a stored size reads back the same`() throws {
      let stored = try JSONEncoder().encode([TextSize(percent: 150)])

      #expect(try JSONDecoder().decode([TextSize].self, from: stored) == [TextSize(percent: 150)])
    }

    @Test
    func `it's stored as its percentage alone`() throws {
      let stored = try JSONEncoder().encode([TextSize(percent: 150)])

      #expect(String(bytes: stored, encoding: .utf8) == "[150]")
    }

    @Test
    func `a stored size that's no longer a step takes the nearest`() throws {
      #expect(try JSONDecoder().decode([TextSize].self, from: Data("[190]".utf8)) == [TextSize(percent: 200)])
    }

    @Test(arguments: ["\"big\"", "112.5", "{}", "1e400"])
    func `a stored size that can't be read is the normal one`(stored: String) throws {
      #expect(try JSONDecoder().decode([TextSize].self, from: Data("[\(stored)]".utf8)) == [.normal])
    }
  }

  // MARK: Private

  private static let biggest = TextSize(percent: 200)
  private static let smallest = TextSize(percent: 50)

}
