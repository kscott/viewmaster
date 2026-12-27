import Foundation

/// What the app serves the page for one address: a file's bytes, and the type they are. An image may be
/// converted on the way; the file itself is never touched (spec 008, research).
public struct PageFile: Equatable, Sendable {

  // MARK: Lifecycle

  /// Reads the file `address` names.
  public init(at address: URL) throws {
    guard let file = PageAddress.file(at: address) else {
      throw URLError(.unsupportedURL)
    }

    let contents = try Data(contentsOf: file)
    let type = PageAddress.mimeType(of: file)

    if file.pathExtension.lowercased() == "icns" {
      // WebKit can't draw an icon file.
      data = try Bitmap(contents).largest(as: .png)
      mimeType = "image/png"
    } else if type == "image/jpeg", PageAddress.isVersioned(address), let tiff = try? Bitmap(contents).largest(as: .tiff) {
      // WebKit takes over a second to draw a phone's photo from JPEG, and the Mac a tenth of that.
      data = tiff
      mimeType = "image/tiff"
    } else {
      data = contents
      mimeType = type
    }
  }

  // MARK: Public

  public let data: Data
  public let mimeType: String

}
