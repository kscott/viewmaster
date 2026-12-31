import Foundation
import Testing
@testable import ViewmasterCore

enum PageMoveSpec {

  // MARK: Internal

  struct ByItself {
    @Test(arguments: ["file:///site/other.html", "https://example.com/", "viewmaster-file:///site/page.html", "about:blank"])
    func `a page can't go anywhere else by itself`(address: String) throws {
      #expect(try move(to: address) == .refuse)
    }

    @Test(arguments: ["file:///site/page.html", "file:///site/page.html?tab=2", "file:///site/page.html#end"])
    func `a page can go anywhere within itself`(address: String) throws {
      #expect(try move(to: address) == .goAhead)
    }
  }

  struct Blank {
    /// WebKit's `about:blank` has no path, and Swift's has one.
    @Test
    func `a page with no address of its own loads`() throws {
      let blank = try #require(URL(string: "about:blank"))
      let webKits = try #require(NSURL(string: "about:blank")) as URL

      #expect(PageMove(to: webKits, from: blank, isInFrame: false, isHis: false).answer == .goAhead)
    }
  }

  struct AtHisClick {
    @Test(arguments: ["file:///site/other.html", "https://example.com/"])
    func `anywhere else is a link he followed`(address: String) throws {
      #expect(try move(to: address, isHis: true) == .follow)
    }

    @Test(arguments: ["file:///site/page.html#end", "file:///site/page.html#"])
    func `another place in the page is a jump`(address: String) throws {
      #expect(try move(to: address, isHis: true) == .jump)
    }

    @Test
    func `the page loading itself again isn't a jump`() throws {
      #expect(try move(to: "file:///site/page.html", isHis: true) == .goAhead)
    }
  }

  struct Frames {
    @Test(arguments: [true, false])
    func `a frame goes where it likes`(isHis: Bool) throws {
      #expect(try move(to: "https://example.com/", isInFrame: true, isHis: isHis) == .goAhead)
    }
  }

  // MARK: Private

  private static func move(to address: String, isInFrame: Bool = false, isHis: Bool = false) throws -> PageMove.Answer {
    let page = URL(fileURLWithPath: "/site/page.html")
    return try PageMove(to: #require(URL(string: address)), from: page, isInFrame: isInFrame, isHis: isHis).answer
  }

}
