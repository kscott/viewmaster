import Testing
@testable import ViewmasterCore

enum AppVersionSpec {

  // MARK: Internal

  struct Reading {
    @Test
    func `three numbers separated by dots are a version`() throws {
      let version = try #require(AppVersion("1.12.3"))
      #expect(version.description == "1.12.3")
    }

    @Test
    func `the trailing newline VERSION ends with is ignored`() {
      #expect(AppVersion("0.1.0\n") == AppVersion("0.1.0"))
    }

    @Test
    func `two numbers aren't a version`() {
      #expect(AppVersion("1.2") == nil)
    }

    @Test
    func `four numbers aren't a version`() {
      #expect(AppVersion("1.2.3.4") == nil)
    }

    @Test
    func `a part that isn't a number isn't a version`() {
      #expect(AppVersion("1.2.x") == nil)
    }

    @Test
    func `a negative part isn't a version`() {
      #expect(AppVersion("-1.0.0") == nil)
    }

    @Test(arguments: ["1..0", "1..2.3", "1.2.3."])
    func `an empty part isn't a version`(text: String) {
      #expect(AppVersion(text) == nil)
    }

    @Test
    func `empty text isn't a version`() {
      #expect(AppVersion("") == nil)
    }

    @Test
    func `leading zeros read as the number`() {
      #expect(AppVersion("01.0.0")?.description == "1.0.0")
    }
  }

  struct ReleaseName {
    @Test
    func `a version before 1 is called a beta`() {
      #expect(version("0.5.0").releaseName == "0.5.0 beta")
    }

    @Test
    func `from 1 on it's the number alone`() {
      #expect(version("1.0.0").releaseName == "1.0.0")
    }
  }

  struct Ordering {
    @Test
    func `a higher major version is newer whatever the rest`() {
      #expect(version("2.0.0") > version("1.99.99"))
    }

    @Test
    func `parts compare as numbers, not text`() {
      #expect(version("0.10.0") > version("0.9.0"))
    }

    @Test
    func `the patch number breaks a tie`() {
      #expect(version("0.1.1") > version("0.1.0"))
    }

    @Test
    func `the same numbers are the same version`() {
      #expect(!(version("0.1.0") < version("0.1.0")))
    }
  }

  struct Rising {
    @Test
    func `a release newer than the last published one may go out`() {
      #expect(throws: Never.self) { try version("0.2.0").checkIsNewer(than: version("0.1.0")) }
    }

    @Test
    func `the first release may go out`() {
      #expect(throws: Never.self) { try version("0.1.0").checkIsNewer(than: nil) }
    }

    @Test
    func `a release equal to the last published one is refused`() {
      #expect(throws: ReleaseProblem.versionNotRising(new: version("0.1.0"), published: version("0.1.0"))) {
        try version("0.1.0").checkIsNewer(than: version("0.1.0"))
      }
    }

    @Test
    func `a release older than the last published one is refused`() {
      #expect(throws: ReleaseProblem.versionNotRising(new: version("0.1.0"), published: version("0.2.0"))) {
        try version("0.1.0").checkIsNewer(than: version("0.2.0"))
      }
    }
  }

  // MARK: Private

  private static func version(_ text: String) -> AppVersion {
    AppVersion(text) ?? AppVersion(major: 0, minor: 0, patch: 0)
  }

}
