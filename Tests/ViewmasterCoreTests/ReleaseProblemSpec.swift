import Testing
@testable import ViewmasterCore

enum ReleaseProblemSpec {
  struct Messages {
    @Test
    func `missing notes name the file to write`() {
      #expect(
        ReleaseProblem.notesMissing(path: "Distribution/release-notes/0.2.0.md").message
          == "No approved release notes: Distribution/release-notes/0.2.0.md doesn't exist."
      )
    }

    @Test
    func `empty notes name the version`() {
      #expect(
        ReleaseProblem.notesEmpty(AppVersion(major: 0, minor: 2, patch: 0)).message
          == "The release notes for 0.2.0 are empty."
      )
    }

    @Test
    func `a version that doesn't rise names both versions`() {
      let problem = ReleaseProblem.versionNotRising(
        new: AppVersion(major: 0, minor: 1, patch: 0),
        published: AppVersion(major: 0, minor: 1, patch: 0),
      )

      #expect(problem.message == "VERSION is 0.1.0, but 0.1.0 is already published. Raise VERSION.")
    }

    @Test
    func `a bad version quotes what it got`() {
      #expect(ReleaseProblem.badVersion("1.2").message == "“1.2” isn't a version (major.minor.patch).")
    }

    @Test
    func `a failed feed check says what the check found`() {
      #expect(ReleaseProblem.feedCheckFailed("It lists: nothing.").message == "It lists: nothing.")
    }

    @Test
    func `a bad argument names it and says what's wrong`() {
      #expect(
        ReleaseProblem.badArgument(name: "--length", reason: "must be more than 0").message
          == "--length must be more than 0."
      )
    }
  }
}
