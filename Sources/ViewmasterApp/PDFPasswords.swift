import Foundation

/// The passwords that opened PDFs, so that saving one again or going back to it doesn't ask twice. Kept only
/// here, in memory, until he quits: never stored, logged or shown (spec 012, FR-012).
@MainActor
final class PDFPasswords {

  // MARK: Internal

  /// Every window's.
  static let shared = PDFPasswords()

  func password(for file: URL?) -> String? {
    file.flatMap { passwords[$0.path] }
  }

  func keep(_ password: String, for file: URL) {
    passwords[file.path] = password
  }

  // MARK: Private

  private var passwords = [String: String]()

}
