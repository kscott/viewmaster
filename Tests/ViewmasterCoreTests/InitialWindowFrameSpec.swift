import CoreGraphics
import Testing
@testable import ViewmasterCore

enum InitialWindowFrameSpec {

  // MARK: Internal

  struct LargeScreen {
    @Test
    func `a new window is as wide as the sidebar and a full text column`() {
      #expect(frame(in: ultrawide).width == InitialWindowFrame.preferredWidth)
    }

    @Test
    func `a new window is nearly the screen's full height, like a reading window`() {
      #expect(frame(in: ultrawide).height == ultrawide.height - 2 * InitialWindowFrame.margin)
    }

    @Test
    func `a new window is centered on the screen`() {
      let window = frame(in: ultrawide)

      #expect(CGPoint(x: window.midX, y: window.midY) == CGPoint(x: ultrawide.midX, y: ultrawide.midY))
    }
  }

  struct SmallScreen {
    @Test
    func `a new window never runs off a narrow screen`() {
      let narrow = CGRect(x: 0, y: 0, width: 1000, height: 800)

      #expect(frame(in: narrow).width == 1000 - 2 * InitialWindowFrame.margin)
    }

    @Test
    func `a new window is never smaller than the window's minimum`() {
      let tiny = CGRect(x: 0, y: 0, width: 600, height: 400)

      #expect(frame(in: tiny).size == InitialWindowFrame.minimumSize)
    }
  }

  // MARK: Private

  /// The visible part of a 2560 × 1080 display, below the menu bar.
  private static let ultrawide = CGRect(x: 0, y: 0, width: 2560, height: 1050)

  private static func frame(in screen: CGRect) -> CGRect {
    InitialWindowFrame.frame(in: screen)
  }

}
