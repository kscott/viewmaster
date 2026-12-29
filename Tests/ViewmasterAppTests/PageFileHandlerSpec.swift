import Foundation
import Testing
import ViewmasterCore
import WebKit
@testable import ViewmasterApp

// MARK: - PageFileHandlerSpec

/// Files served to a page, with a request that records what it hears in place of WebKit's.
@Suite(.oneAtATime)
@MainActor
struct PageFileHandlerSpec {

  // MARK: Lifecycle

  init() throws {
    folder = try TestFolder(named: "Served")
  }

  // MARK: Internal

  @Test
  func `a file is sent whole, with its type`() async throws {
    let request = try RecordingTask(for: note())
    PageFileHandler().webView(WKWebView(), start: request)
    try await Wait.until { request.heard == ["text/plain", "“text”", "finished"] }
  }

  @Test
  func `a file that's gone fails`() async throws {
    let request = RecordingTask(for: folder.url.appending(path: "gone.png"))
    PageFileHandler().webView(WKWebView(), start: request)
    try await Wait.until { request.heard == ["failed"] }
  }

  @Test
  func `a file the page stopped wanting isn't sent`() async throws {
    let handler = PageFileHandler()
    let dropped = try RecordingTask(for: note())
    let wanted = try RecordingTask(for: note())
    handler.webView(WKWebView(), start: dropped)
    handler.webView(WKWebView(), stop: dropped)
    handler.webView(WKWebView(), start: wanted)
    try await Wait.until { wanted.heard.last == "finished" }
    #expect(dropped.heard.isEmpty)
  }

  // MARK: Private

  private let folder: TestFolder

  private func note() throws -> URL {
    let file = folder.url.appending(path: "note.txt")
    try Data("text".utf8).write(to: file)
    return file
  }

}

// MARK: - RecordingTask

private final class RecordingTask: NSObject, WKURLSchemeTask {

  // MARK: Lifecycle

  init(for file: URL) {
    request = URLRequest(url: PageAddress.address(of: file))
  }

  // MARK: Internal

  let request: URLRequest
  private(set) var heard = [String]()

  func didReceive(_ response: URLResponse) {
    heard.append(response.mimeType ?? "no type")
  }

  func didReceive(_ data: Data) {
    heard.append("“\(String(decoding: data, as: UTF8.self))”")
  }

  func didFinish() {
    heard.append("finished")
  }

  func didFailWithError(_: any Error) {
    heard.append("failed")
  }

}
