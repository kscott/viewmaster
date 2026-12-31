import Foundation
import WebKit

/// Keeps an HTML file from loading anything from disk as a script but a script: a page can import another file as
/// a module and read what's in it, and not every version of WebKit refuses (spec 011, FR-004).
@MainActor
enum ScriptBlock {

  // MARK: Internal

  /// The block, ready to add to a web view. It has to be there before the page loads.
  static func rules() async throws -> WKContentRuleList {
    let rules = try await WKContentRuleListStore.default().compileContentRuleList(
      forIdentifier: "ScriptBlock",
      encodedContentRuleList: source,
    )

    guard let rules else {
      throw CocoaError(.featureUnsupported)
    }

    return rules
  }

  // MARK: Private

  /// WebKit's own form for such rules, where a later one can take back an earlier one. It has no "or", so an address
  /// that ends at the file's name and one that goes on after it each have their own.
  private static let source = #"""
    [
      {
        "trigger": { "url-filter": "^file:", "resource-type": ["script"] },
        "action": { "type": "block" }
      },
      {
        "trigger": { "url-filter": "^file:[^?#]*\\.m?js$", "resource-type": ["script"] },
        "action": { "type": "ignore-previous-rules" }
      },
      {
        "trigger": { "url-filter": "^file:[^?#]*\\.m?js[?#]", "resource-type": ["script"] },
        "action": { "type": "ignore-previous-rules" }
      }
    ]
    """#

}
