import Foundation
import ViewmasterCore

/// `--name value` pairs, each read as the type its command needs.
struct Options {

  // MARK: Lifecycle

  init(_ arguments: ArraySlice<String>) {
    let pairs = stride(from: arguments.startIndex, to: arguments.endIndex - 1, by: 2).map { index in
      (arguments[index], arguments[index + 1])
    }

    values = Dictionary(pairs) { first, _ in first }
  }

  // MARK: Internal

  func value(_ name: String) throws(ReleaseProblem) -> String {
    guard let value = values[name] else {
      throw ReleaseProblem.badArgument(name: name, reason: "is missing")
    }

    return value
  }

  func number(_ name: String) throws(ReleaseProblem) -> Int {
    guard let number = try Int(value(name)) else {
      throw ReleaseProblem.badArgument(name: name, reason: "must be a whole number")
    }

    return number
  }

  func url(_ name: String) throws(ReleaseProblem) -> URL {
    guard let url = try URL(string: value(name)) else {
      throw ReleaseProblem.badArgument(name: name, reason: "isn't a URL")
    }

    return url
  }

  func date(_ name: String) throws(ReleaseProblem) -> Date {
    guard let date = try ISO8601DateFormatter().date(from: value(name)) else {
      throw ReleaseProblem.badArgument(name: name, reason: "must be an ISO 8601 date, like 2026-12-12T17:00:00Z")
    }

    return date
  }

  // MARK: Private

  private let values: [String: String]

}
