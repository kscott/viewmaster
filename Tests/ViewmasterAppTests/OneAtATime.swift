import Foundation
import Testing

// MARK: - OneAtATime

/// For tests that use a window: they take turns, across every file, since there's one app, one mouse
/// and one keyboard. Everything else still runs in parallel.
struct OneAtATime: SuiteTrait, TestTrait, TestScoping {

  /// Whether the test running now has the turn.
  @TaskLocal static var hasTurn = false

  let isRecursive = true

  func provideScope(
    for test: Test,
    testCase: Test.Case?,
    performing function: @Sendable () async throws -> Void,
  ) async throws {
    // A suite on its own does nothing, and a trait given twice is one turn.
    guard testCase != nil, !Self.hasTurn else {
      try await function()
      return
    }

    await Turns.shared.take()

    // Every test starts at once and then waits its turn, so this is how scripts/run-tests can name the
    // one that's stuck.
    FileHandle.standardError.write(Data("Turn: \(test.name)\n".utf8))

    do {
      try await Self.$hasTurn.withValue(true) { try await function() }
      await Turns.shared.pass()
    } catch {
      await Turns.shared.pass()
      throw error
    }
  }

}

extension Trait where Self == OneAtATime {
  static var oneAtATime: Self {
    Self()
  }
}

// MARK: - Turns

/// Whose turn it is, in the order they asked. On the main actor, as the windows are.
@MainActor
private final class Turns {

  // MARK: Internal

  static let shared = Turns()

  func take() async {
    if isTaken {
      await withCheckedContinuation { waiting.append($0) }
    }

    isTaken = true
  }

  func pass() {
    if waiting.isEmpty {
      isTaken = false
    } else {
      waiting.removeFirst().resume()
    }
  }

  // MARK: Private

  private var isTaken = false
  private var waiting = [CheckedContinuation<Void, Never>]()

}
