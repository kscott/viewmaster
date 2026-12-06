import Foundation
import ViewmasterCore

// MARK: - ReleaseTool

/// `viewmaster-release`: how `scripts/release` asks Core its release questions
/// (specs/002-sparkle-updates/contracts/release-tool.md). Reads arguments and files, prints Core's
/// answer; any failure prints Core's message to stderr and exits 1. Decides nothing itself.
enum ReleaseTool {

  // MARK: Internal

  static func run(_ arguments: [String]) -> Int32 {
    do {
      try FileHandle.standardOutput.write(contentsOf: Data(answer(arguments).utf8))
      return 0
    } catch let problem as ReleaseProblem {
      FileHandle.standardError.write(Data("release: \(problem.message)\n".utf8))
      return 1
    } catch {
      FileHandle.standardError.write(Data("release: \(error.localizedDescription)\n".utf8))
      return 1
    }
  }

  // MARK: Private

  private static let usage = """
    usage: viewmaster-release notes <version> <notes.md>
           viewmaster-release rises <version> <published version | none>
           viewmaster-release appcast --version V --url U --length N --signature S --notes FILE --date ISO8601
           viewmaster-release verify-feed --version V --url U <feed.xml>
    """

  private static func answer(_ arguments: [String]) throws -> String {
    switch arguments.first {
    case "notes" where arguments.count == 3:
      try notes(version: version(arguments[1]), file: arguments[2]).html
    case "rises" where arguments.count == 3:
      try rises(version(arguments[1]), published: arguments[2])
    case "appcast":
      try appcast(Options(arguments.dropFirst()))
    case "verify-feed" where arguments.count == 6:
      try verifyFeed(Options(arguments.dropFirst().dropLast()), file: arguments[5])
    default:
      throw ReleaseProblem.badArgument(name: "the command", reason: "isn't one of these:\n\(usage)")
    }
  }

  private static func appcast(_ options: Options) throws -> String {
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

  private static func rises(_ new: AppVersion, published: String) throws -> String {
    try new.checkIsNewer(than: published == "none" ? nil : version(published))
    return ""
  }

  private static func verifyFeed(_ options: Options, file: String) throws -> String {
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

  private static func version(_ text: String) throws -> AppVersion {
    guard let version = AppVersion(text) else {
      throw ReleaseProblem.badVersion(text)
    }

    return version
  }

  private static func notes(version: AppVersion, file: String) throws -> ReleaseNotes {
    let url = URL(fileURLWithPath: file)
    guard let markdown = try? String(contentsOf: url, encoding: .utf8) else {
      throw ReleaseProblem.notesMissing(path: file)
    }

    return try ReleaseNotes(markdown: markdown, version: version, folder: url.deletingLastPathComponent())
  }

}

// MARK: - Options

/// `--name value` pairs, each read as the type its command needs.
private struct Options {

  // MARK: Lifecycle

  init(_ arguments: ArraySlice<String>) {
    let pairs = stride(from: arguments.startIndex, to: arguments.endIndex - 1, by: 2).map { index in
      (arguments[index], arguments[index + 1])
    }

    values = Dictionary(pairs) { first, _ in first }
  }

  // MARK: Internal

  func value(_ name: String) throws -> String {
    guard let value = values[name] else {
      throw ReleaseProblem.badArgument(name: name, reason: "is missing")
    }

    return value
  }

  func number(_ name: String) throws -> Int {
    guard let number = try Int(value(name)) else {
      throw ReleaseProblem.badArgument(name: name, reason: "must be a whole number")
    }

    return number
  }

  func url(_ name: String) throws -> URL {
    guard let url = try URL(string: value(name)) else {
      throw ReleaseProblem.badArgument(name: name, reason: "isn't a URL")
    }

    return url
  }

  func date(_ name: String) throws -> Date {
    guard let date = try ISO8601DateFormatter().date(from: value(name)) else {
      throw ReleaseProblem.badArgument(name: name, reason: "must be an ISO 8601 date, like 2026-12-12T17:00:00Z")
    }

    return date
  }

  // MARK: Private

  private let values: [String: String]

}

exit(ReleaseTool.run(Array(CommandLine.arguments.dropFirst())))
