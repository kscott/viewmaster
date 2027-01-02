import CoreGraphics
import Foundation

/// What a PDF's bytes turn out to be, before the viewer gets them (spec 012, FR-012, FR-015).
public enum PDFFile: Equatable, Sendable {
  /// Not a PDF, whatever its name says, or too broken to have a page.
  case damaged

  /// It takes a password, and hasn't been given the right one.
  case locked

  case readable(pageCount: Int)

  // MARK: Lifecycle

  public init(_ data: Data, password: String? = nil) {
    guard let document = CGDataProvider(data: data as CFData).flatMap(CGPDFDocument.init) else {
      self = .damaged
      return
    }

    guard document.isUnlocked || password.map({ document.unlockWithPassword($0) }) == true else {
      self = .locked
      return
    }

    let pageCount = document.numberOfPages
    self = pageCount > 0 ? .readable(pageCount: pageCount) : .damaged
  }
}
