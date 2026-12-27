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

  /// `file`'s address with its `version` after a `?`, so that a changed file has another address and the
  /// page loads it again (spec 008).
  public static func address(of file: URL, version: String) -> URL {
    address(of: file).appending(queryItems: [URLQueryItem(name: "version", value: version)])
  }

  /// Whether an address has a version, as a picture file's does on its own page; an image in a note has none.
  public static func isVersioned(_ address: URL) -> Bool {
    address.absoluteString.contains("?version=")
  }

  /// The file an address names, with any fragment but no version; nil for any other kind of URL. Any other
  /// `?` stays: a link to a note with one in its name may have it plain.
  public static func file(at address: URL) -> URL? {
    guard address.scheme?.lowercased() == scheme, (address.host() ?? "").isEmpty else {
      return nil
    }

    let named = address.absoluteString.dropFirst(scheme.count + 3).replacing(/\?version=[^#]*/, with: "")
    return URL(string: fileSchemePrefix + named)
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
