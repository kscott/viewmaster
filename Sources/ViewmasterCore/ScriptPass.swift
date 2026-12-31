import CryptoKit
import Foundation

/// The secret that Viewmaster's own scripts carry in a page it writes, so nothing else in the page can run.
enum ScriptPass {

  // MARK: Internal

  /// The same for the same page, so one made again unchanged is still equal; another as soon as the page
  /// changes, so having read one is no use for writing the next.
  static func pass(for fragment: String, of file: URL, key: SymmetricKey = launchKey) -> String {
    let code = HMAC<SHA256>.authenticationCode(for: Data("\(file.path)\n\(fragment)".utf8), using: key)
    return Data(code).base64EncodedString()
  }

  // MARK: Private

  /// Made at launch and never written down.
  private static let launchKey = SymmetricKey(size: .bits256)

}
