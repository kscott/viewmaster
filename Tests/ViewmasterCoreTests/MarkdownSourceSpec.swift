import Foundation
import Testing
@testable import ViewmasterCore

enum MarkdownSourceSpec {
  struct Folder {
    @Test
    func `a file's source lives in the folder that holds it`() {
      let file = URL(fileURLWithPath: "/notes/projects/plan.md")

      #expect(MarkdownSource(text: "", file: file).folder.path == "/notes/projects")
    }
  }
}
