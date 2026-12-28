import Testing

/// Waits for things that happen in their own time.
@MainActor
enum Wait {
  /// Everything a test waits for takes well under a second here; GitHub's Mac, or a busy one, is several
  /// times slower. Only a test that fails waits this long.
  static let limit = Duration.seconds(15)

  /// Returns once `isDone`; fails at the limit.
  static func until(_ isDone: () async throws -> Bool) async throws {
    let start = ContinuousClock.now

    while try await !isDone() {
      try #require(ContinuousClock.now - start < limit, "It never got there.")
      try await Task.sleep(for: .milliseconds(10))
    }
  }
}
