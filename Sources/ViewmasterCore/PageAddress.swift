import Foundation
import UniformTypeIdentifiers

/// The addresses the page loads its files by: a file's path under the app's own scheme, which
/// the app serves itself, so files on any volume load (#27). WebKit's own file access stops at
/// the boot volume's mount points.
public enum PageAddress {

  // MARK: Public

  /// The scheme the app registers with the web view.
  public static let scheme = "viewmaster-file"

  /// `file`'s address; a folder's keeps its trailing slash, so relative links resolve inside it.
  public static func address(of file: URL) -> URL {
    let path = file.absoluteURL.absoluteString.dropFirst(fileSchemePrefix.count)
    return URL(string: "\(scheme)://\(path)") ?? file
  }

  /// The file an address names, with any fragment; nil for any other kind of URL.
  public static func file(at address: URL) -> URL? {
    guard address.scheme?.lowercased() == scheme, (address.host() ?? "").isEmpty else {
      return nil
    }

    return URL(string: fileSchemePrefix + address.absoluteString.dropFirst(scheme.count + 3))
  }

  /// The type a file is served as: the page and the theme's own kinds by name, anything else by
  /// what the system knows of its extension.
  public static func mimeType(of file: URL) -> String {
    let fileExtension = file.pathExtension.lowercased()
    return pageTypes[fileExtension]
      ?? UTType(filenameExtension: fileExtension)?.preferredMIMEType
      ?? "application/octet-stream"
  }

  // MARK: Private

  private static let fileSchemePrefix = "file://"

  private static let pageTypes = [
    "html": "text/html",
    "css": "text/css",
    "js": "text/javascript",
  ]

}
