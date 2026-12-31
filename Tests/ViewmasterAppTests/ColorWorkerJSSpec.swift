import Testing
@testable import ViewmasterApp

/// `color-worker.js`, beside the page of a file too long to color as it loads.
@Suite(.oneAtATime)
@MainActor
struct ColorWorkerJSSpec {
  @Test
  func `a long file of code is colored to its end`() async throws {
    let code = String(repeating: "let answer = 42\n", count: 7000)
    let pane = try await QuietPane(files: ["long.swift": code])
    try await pane.waitForPage("document.querySelectorAll('.viewmaster-source .hljs-keyword').length", toBe: "7000")
  }
}
