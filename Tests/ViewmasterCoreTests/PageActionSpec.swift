import Foundation
import Testing
@testable import ViewmasterCore

enum PageActionSpec {

  // MARK: Internal

  struct Clicks {
    @Test
    func `what follows a click at once is his doing`() {
      #expect(PageAction(at: clicked).led(to: other, at: clicked + 0.5))
    }

    @Test
    func `what follows later is the page's own`() {
      #expect(!PageAction(at: clicked).led(to: other, at: clicked + PageAction.leadsFor))
    }
  }

  struct Menus {
    @Test
    func `the link he opened a menu on is his whenever he picks it`() {
      #expect(PageAction(at: clicked, menuOn: link).led(to: link, at: clicked + 60))
    }

    @Test
    func `another link isn't, once the time is up`() {
      #expect(!PageAction(at: clicked, menuOn: link).led(to: other, at: clicked + 60))
    }
  }

  // MARK: Private

  private static let clicked = Date(timeIntervalSinceReferenceDate: 0)
  private static let link = URL(fileURLWithPath: "/site/link.html")
  private static let other = URL(fileURLWithPath: "/site/other.html")

}
