import CryptoKit
import Foundation
import Testing
@testable import ViewmasterCore

enum ScriptPassSpec {

  // MARK: Internal

  struct Passes {
    @Test
    func `the same page has the same pass`() {
      #expect(pass("<p>One") == pass("<p>One"))
    }

    @Test
    func `a page that changed has another`() {
      #expect(pass("<p>One") != pass("<p>Two"))
    }

    @Test
    func `the same text in another file has another`() {
      #expect(pass("<p>One") != pass("<p>One", of: "/notes/other.md"))
    }

    @Test
    func `another launch gives another`() {
      #expect(pass("<p>One") != ScriptPass.pass(for: "<p>One", of: plan, key: SymmetricKey(size: .bits256)))
    }
  }

  // MARK: Private

  private static let plan = URL(fileURLWithPath: "/notes/plan.md")
  private static let key = SymmetricKey(size: .bits256)

  private static func pass(_ fragment: String, of path: String = "/notes/plan.md") -> String {
    ScriptPass.pass(for: fragment, of: URL(fileURLWithPath: path), key: key)
  }

}
