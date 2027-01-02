import Foundation
import Testing
@testable import ViewmasterCore

enum TrailSpec {

  // MARK: Internal

  struct Ends {
    @Test(arguments: [Trail.Direction.back, .forward])
    func `a new trail has nowhere to go`(direction: Trail.Direction) {
      #expect(Trail(item: a).next(direction) == nil)
    }

    @Test(arguments: [Trail.Direction.back, .forward])
    func `going past an end stays put`(direction: Trail.Direction) {
      var trail = Trail(item: a)
      trail.go(direction)

      #expect(trail.current.item == a)
    }

    @Test(arguments: [Trail.Direction.back, .forward])
    func `forgetting past an end changes nothing`(direction: Trail.Direction) {
      var trail = Trail(item: a)
      trail.forget(direction)

      #expect(trail == Trail(item: a))
    }
  }

  struct Moving {
    @Test
    func `back goes to what showed before`() {
      var trail = visiting(a, b, c)
      trail.go(.back)

      #expect(trail.current.item == b)
    }

    @Test
    func `forward returns to where back came from`() {
      var trail = visiting(a, b, c)
      trail.go(.back)
      trail.go(.back)
      trail.go(.forward)

      #expect(trail.current.item == b)
    }

    @Test
    func `the opened folder is somewhere to go back to`() {
      var trail = visiting(nil, a)
      trail.go(.back)

      #expect(trail.current.item == nil)
    }

    @Test
    func `going somewhere new drops what was forward`() {
      var trail = visiting(a, b)
      trail.go(.back)
      trail.visit(c, by: .click, at: start)

      #expect(trail.next(.forward) == nil)
    }

    @Test
    func `an item visited twice is there twice`() {
      var trail = visiting(a, b, a)
      trail.go(.back)
      trail.go(.back)

      #expect(trail.current.item == a)
    }
  }

  struct Jumping {
    @Test
    func `a jump in the page is somewhere to go back from`() {
      var trail = Trail(item: a)
      trail.jump()

      #expect(trail.next(.back)?.item == a)
    }

    @Test
    func `a jump drops what was forward`() {
      var trail = visiting(a, b)
      trail.go(.back)
      trail.jump()

      #expect(trail.next(.forward) == nil)
    }
  }

  struct Places {
    @Test
    func `going back starts at the place and size he left`() {
      var trail = Trail(item: a)
      trail.leave(trail.current.id, at: .scrolled(PageOffset(down: 420)), size: TextSize(percent: 150))
      trail.visit(b, by: .click, at: start)

      #expect(trail.next(.back)?.start == .place(.scrolled(PageOffset(down: 420)), size: TextSize(percent: 150)))
    }

    @Test
    func `going back to a picture finds it zoomed as he left it`() {
      var trail = Trail(item: a)
      trail.leave(trail.current.id, at: .start, size: .normal, zoom: .percent(100))
      trail.visit(b, by: .click, at: start)

      #expect(trail.next(.back)?.zoom == .percent(100))
    }

    @Test
    func `going back to an HTML page finds it zoomed as he left it`() {
      var trail = Trail(item: a)
      trail.leave(trail.current.id, at: .start, size: .normal, pageZoom: TextSize(percent: 150))
      trail.visit(b, by: .click, at: start)

      #expect(trail.next(.back)?.pageZoom == TextSize(percent: 150))
    }

    @Test
    func `going back to a PDF finds its thumbnails as he left them`() {
      var trail = Trail(item: a)
      trail.leave(trail.current.id, at: .start, size: .normal, showsThumbnails: true)
      trail.visit(b, by: .click, at: start)

      #expect(trail.next(.back)?.showsThumbnails == true)
    }

    @Test
    func `each visit to an item keeps its own place`() {
      var trail = Trail(item: a)
      trail.leave(trail.current.id, at: .scrolled(PageOffset(down: 100)), size: .normal)
      trail.jump()
      trail.leave(trail.current.id, at: .scrolled(PageOffset(down: 900)), size: .normal)

      #expect(trail.next(.back)?.position == .scrolled(PageOffset(down: 100)))
    }

    @Test
    func `a place that comes in after he left goes to the stop it's for`() {
      var trail = Trail(item: a)
      let left = trail.current.id
      trail.visit(b, by: .click, at: start)
      trail.leave(left, at: .scrolled(PageOffset(down: 300)), size: .normal)

      #expect(trail.next(.back)?.position == .scrolled(PageOffset(down: 300)))
    }

    @Test
    func `a place for a stop that's gone is dropped`() {
      var trail = visiting(a, b)
      let gone = trail.current.id
      trail.go(.back)
      trail.forget(.forward)
      let before = trail
      trail.leave(gone, at: .scrolled(PageOffset(down: 300)), size: .normal)

      #expect(trail == before)
    }
  }

  struct ArrowKeys {
    @Test
    func `notes passed quickly aren't kept`() {
      var trail = Trail(item: a)
      trail.visit(b, by: .arrowKey, at: start)
      trail.visit(c, by: .arrowKey, at: start + 0.2)

      #expect(trail.next(.back)?.item == a)
    }

    @Test
    func `a note he paused at is kept`() {
      var trail = Trail(item: a)
      trail.visit(b, by: .arrowKey, at: start)
      trail.visit(c, by: .arrowKey, at: start + Trail.passingTime)

      #expect(trail.next(.back)?.item == b)
    }

    @Test
    func `a note left quickly by a click is kept`() {
      var trail = Trail(item: a)
      trail.visit(b, by: .arrowKey, at: start)
      trail.visit(c, by: .click, at: start + 0.2)

      #expect(trail.next(.back)?.item == b)
    }

    @Test
    func `the note he set out from is kept however soon he leaves it`() {
      var trail = visiting(a, b)
      trail.visit(c, by: .arrowKey, at: start)

      #expect(trail.next(.back)?.item == b)
    }

    @Test
    func `down and straight back up leaves the trail as it was`() {
      let before = visiting(a, b)
      var trail = before
      trail.visit(c, by: .arrowKey, at: start)
      trail.visit(b, by: .arrowKey, at: start + 0.2)

      #expect(trail.current.id == before.current.id)
    }
  }

  struct Forgetting {
    @Test
    func `an item that's gone is skipped going back`() {
      var trail = visiting(a, b, c)
      trail.forget(.back)

      #expect(trail.next(.back)?.item == a)
    }

    @Test
    func `forgetting what's behind keeps him where he is`() {
      var trail = visiting(a, b, c)
      trail.forget(.back)

      #expect(trail.current.item == c)
    }

    @Test
    func `an item that's gone is skipped going forward`() {
      var trail = visiting(a, b, c)
      trail.go(.back)
      trail.go(.back)
      trail.forget(.forward)

      #expect(trail.next(.forward)?.item == c)
    }
  }

  // MARK: Private

  private static let a = URL(fileURLWithPath: "/notes/a.md")
  private static let b = URL(fileURLWithPath: "/notes/b.md")
  private static let c = URL(fileURLWithPath: "/notes/c.md")

  private static let start = Date(timeIntervalSinceReferenceDate: 0)

  /// A trail through `items`, each reached by a click.
  private static func visiting(_ first: URL?, _ items: URL?...) -> Trail {
    items.reduce(into: Trail(item: first)) { $0.visit($1, by: .click, at: start) }
  }

}
