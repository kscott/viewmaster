import Testing

/// Waits for things that happen in their own time.
@MainActor
enum Wait {
  /// Everything a test waits for takes well under a second here; GitHub's Mac, or a busy one, is several
  /// times slower. Only a test that fails waits this long.
  static let limit = Duration.seconds(15)

  /// Returns once `isDone`; fails at the limit, at the line that was waiting, saying what `problem` does.
  static func until(
    sourceLocation: SourceLocation = #_sourceLocation,
    problem: () -> String = { "It never got there." },
    _ isDone: () async throws -> Bool,
  ) async throws {
    let start = ContinuousClock.now

    while try await !isDone() {
      let isInTime = ContinuousClock.now - start < limit
      try #require(isInTime, "\(isInTime ? "" : problem())", sourceLocation: sourceLocation)
      try await Task.sleep(for: .milliseconds(10))
    }
  }
}
