import Foundation
import Testing
@testable import ViewmasterCore

enum UpdaterSetupSpec {

  // MARK: Internal

  struct Starts {
    @Test
    func `an app bundle with a feed and a key starts the updater`() {
      #expect(UpdaterSetup(info: ["SUFeedURL": Self.feed, "SUPublicEDKey": Self.key]) == .start)
    }

    private static let feed = "https://github.com/kscott/viewmaster/releases/latest/download/appcast.xml"
    private static let key = "darIHBtk92tG1B/VWSRMaWFxVkpDHKjk846RLn0SnE0="
  }

  struct Off {
    @Test
    func `a build with no Info.plist, as under swift run, leaves it off`() {
      #expect(UpdaterSetup(info: [:]) == .off)
    }

    @Test
    func `no update key leaves it off`() {
      #expect(UpdaterSetup(info: ["SUFeedURL": feed]) == .off)
    }

    @Test
    func `an empty update key leaves it off`() {
      #expect(UpdaterSetup(info: ["SUFeedURL": feed, "SUPublicEDKey": ""]) == .off)
    }

    @Test
    func `no feed leaves it off`() {
      #expect(UpdaterSetup(info: ["SUPublicEDKey": key]) == .off)
    }

    @Test
    func `a feed over plain HTTP leaves it off`() {
      #expect(UpdaterSetup(info: ["SUFeedURL": "http://example.com/appcast.xml", "SUPublicEDKey": key]) == .off)
    }

    @Test
    func `a feed that isn't text leaves it off`() {
      #expect(UpdaterSetup(info: ["SUFeedURL": 42, "SUPublicEDKey": key]) == .off)
    }
  }

  // MARK: Private

  private static let feed = "https://example.com/appcast.xml"
  private static let key = "a2V5"

}
