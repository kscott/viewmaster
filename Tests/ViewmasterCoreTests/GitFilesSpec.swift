import Foundation
import Testing
@testable import ViewmasterCore

enum GitFilesSpec {
  struct Contains {
    @Test(arguments: ["/app/.git", "/app/.git/config", "/app/.git/refs/heads/main", "/app/.GIT/config"])
    func `git's folder, and everything in it, is git's own`(path: String) {
      #expect(GitFiles.contains(URL(fileURLWithPath: path)))
    }

    @Test(arguments: ["/app", "/app/.gitignore", "/app/.github/ci.yml", "/app/notes.git/plan.md", "/app/git/plan.md"])
    func `a name that's only like it isn't`(path: String) {
      #expect(!GitFiles.contains(URL(fileURLWithPath: path)))
    }
  }
}
