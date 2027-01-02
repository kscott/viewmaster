import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@MainActor
struct PDFSearchSpec {

  // MARK: Internal

  @Test
  func `it finds text on every page`() async throws {
    #expect(try await pages(in: SamplePDF.numbered(3)) == [0, 1, 2])
  }

  @Test
  func `a locked PDF is searched with its password`() async throws {
    let data = try SamplePDF.data(pages: ["swordfish"], password: "secret")
    #expect(try await pages(in: data, password: "secret") == [0])
  }

  @Test
  func `what PDFKit can't read has no matches`() async throws {
    #expect(try await pages(in: Data("not a PDF".utf8)).isEmpty)
  }

  @Test
  func `a canceled search gives no answer`() async throws {
    let search = try PDFSearch(data: SamplePDF.numbered(3), password: nil)
    let pattern = try pattern()

    let task = Task {
      withUnsafeCurrentTask { $0?.cancel() }
      return try await search.matches(of: pattern)
    }

    await #expect(throws: CancellationError.self) { try await task.value }
  }

  // MARK: Private

  private func pages(in data: Data, password: String? = nil) async throws -> [Int] {
    try await PDFSearch(data: data, password: password).matches(of: pattern()).map(\.page)
  }

  private func pattern() throws -> FindPattern {
    try #require(FindPattern(text: "swordfish", options: FindOptions()))
  }

}
