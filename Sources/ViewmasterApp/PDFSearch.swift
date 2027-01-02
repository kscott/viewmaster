import PDFKit
import ViewmasterCore

/// Looks for text in a PDF off the main thread, in a copy of its own that nothing else touches. Its text is read
/// once (spec 012, FR-005, FR-016).
actor PDFSearch {

  // MARK: Lifecycle

  init(data: Data, password: String?) {
    self.data = data
    self.password = password
  }

  // MARK: Internal

  /// Stops as soon as its task is canceled, and goes on from there the next time.
  func matches(of pattern: FindPattern) throws -> [TextMatch] {
    try readText()
    return try pattern.matches(inPages: texts)
  }

  // MARK: Private

  private let data: Data
  private let password: String?

  /// Each page's text, as far as it's been read.
  private var texts = [String]()

  private lazy var document = {
    let document = PDFDocument(data: data)
    password.map { _ = document?.unlock(withPassword: $0) }
    return document
  }()

  private func readText() throws {
    guard let document else {
      return
    }

    while texts.count < document.pageCount {
      try Task.checkCancellation()
      autoreleasepool { texts.append(document.page(at: texts.count)?.string ?? "") }
    }
  }

}
