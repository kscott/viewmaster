import Foundation
import ViewmasterCore

/// `viewmaster-release`: how `scripts/release` asks Core its release questions
/// (specs/002-sparkle-updates/contracts/release-tool.md). Reads arguments and files, replies
/// with Core's answer; any failure replies with Core's message and exit code 1. Decides nothing itself.
enum ReleaseTool {

  // MARK: Internal

  /// What the command prints, and its exit code.
  struct Reply {
    var output = ""
    var errors = ""
    var code: Int32 = 0
  }

  static func run(_ arguments: [String]) -> Reply {
    do {
      return try Reply(output: answer(arguments))
    } catch {
      return Reply(errors: "release: \(error.message)\n", code: 1)
    }
  }

  // MARK: Private

  private static let usage = """
    usage: viewmaster-release notes <version> <notes.md>
           viewmaster-release rises <version> <published version | none>
           viewmaster-release name <version>
           viewmaster-release appcast --version V --url U --length N --signature S --notes FILE --date ISO8601
           viewmaster-release verify-feed --version V --url U <feed.xml>
    """

  private static func answer(_ arguments: [String]) throws(ReleaseProblem) -> String {
    switch arguments.first {
    case "notes" where arguments.count == 3:
      try notes(version: version(arguments[1]), file: arguments[2]).html
    case "rises" where arguments.count == 3:
      try rises(version(arguments[1]), published: arguments[2])
    case "name" where arguments.count == 2:
      try version(arguments[1]).releaseName
    case "appcast":
      try appcast(Options(arguments.dropFirst()))
    case "verify-feed" where arguments.count == 6:
      try verifyFeed(Options(arguments.dropFirst().dropLast()), file: arguments[5])
    default:
      throw ReleaseProblem.badArgument(name: "the command", reason: "isn't one of these:\n\(usage)")
    }
  }

  private static func appcast(_ options: Options) throws(ReleaseProblem) -> String {
    let version = try version(options.value("--version"))
    let item = try AppcastItem(
      version: version,
      downloadURL: options.url("--url"),
      length: options.number("--length"),
      signature: options.value("--signature"),
      notes: notes(version: version, file: options.value("--notes")),
      publishedAt: options.date("--date"),
    )

    return Appcast(item: item).xml
  }

  private static func rises(_ new: AppVersion, published: String) throws(ReleaseProblem) -> String {
    try new.checkIsNewer(than: published == "none" ? nil : version(published))
    return ""
  }

  private static func verifyFeed(_ options: Options, file: String) throws(ReleaseProblem) -> String {
    let version = try version(options.value("--version"))
    let downloadURL = try options.url("--url")
    let feed = (try? Data(contentsOf: URL(fileURLWithPath: file))) ?? Data()
    if let message = Appcast.lists(version, downloadURL: downloadURL, in: feed).message(
      version: version,
      downloadURL: downloadURL,
    ) {
      throw ReleaseProblem.feedCheckFailed(message)
    }

    return ""
  }

  private static func version(_ text: String) throws(ReleaseProblem) -> AppVersion {
    guard let version = AppVersion(text) else {
      throw ReleaseProblem.badVersion(text)
    }

    return version
  }

  private static func notes(version: AppVersion, file: String) throws(ReleaseProblem) -> ReleaseNotes {
    let url = URL(fileURLWithPath: file)
    guard let markdown = try? String(contentsOf: url, encoding: .utf8) else {
      throw ReleaseProblem.notesMissing(path: file)
    }

    return try ReleaseNotes(markdown: markdown, version: version, folder: url.deletingLastPathComponent())
  }

}
