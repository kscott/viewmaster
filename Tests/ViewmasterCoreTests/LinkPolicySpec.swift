import Foundation
import Testing
@testable import ViewmasterCore

enum LinkPolicySpec {

  // MARK: Internal

  struct External {
    @Test
    func `a web link opens in the default browser`() throws {
      #expect(try policy("https://example.com/film") == .openExternally)
    }

    @Test
    func `a plain http link opens in the default browser`() throws {
      #expect(try policy("http://example.com") == .openExternally)
    }

    @Test
    func `a mail link opens in the mail app`() throws {
      #expect(try policy("mailto:ken@example.com") == .openExternally)
    }
  }

  struct InPage {
    @Test
    func `a footnote link scrolls to the footnote`() throws {
      #expect(try policy("file:///notes/projects/#fn1") == .scroll(toID: "fn1"))
    }

    @Test
    func `a footnote link at the page's own address scrolls to the footnote`() throws {
      #expect(try policy("viewmaster-file:///notes/projects/#fn1") == .scroll(toID: "fn1"))
    }

    @Test
    func `an encoded heading ID is decoded`() throws {
      #expect(try policy("file:///notes/projects/#caf%C3%A9") == .scroll(toID: "café"))
    }
  }

  struct Ignored {
    @Test
    func `a link to another note does nothing yet`() throws {
      #expect(try policy("file:///notes/projects/plan.md") == .ignore)
    }

    @Test
    func `a fragment in another folder does nothing yet`() throws {
      #expect(try policy("file:///notes/archive/#top") == .ignore)
    }

    @Test
    func `an empty fragment does nothing`() throws {
      #expect(try policy("file:///notes/projects/#") == .ignore)
    }
  }

  // MARK: Private

  private static func policy(_ link: String) throws -> LinkPolicy {
    let folder = URL(fileURLWithPath: "/notes/projects", isDirectory: true)
    return LinkPolicy(link: try #require(URL(string: link)), folder: folder)
  }

}
