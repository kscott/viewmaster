import Testing
@testable import ViewmasterApp

@MainActor
struct UpdatesSpec {

  // MARK: Lifecycle

  init() {
    let updater = TestUpdater()
    self.updater = updater
    updates = Updates { TestUpdaterController(updater) }
  }

  // MARK: Internal

  @Test
  func `starting checks in the background`() {
    updates.start(info: Self.info)
    #expect(updater.checks == [.inBackground])
  }

  @Test
  func `without a feed and key nothing starts`() {
    updates.start(info: [:])
    #expect(updater.checks.isEmpty)
  }

  @Test
  func `without them none can be asked for, whatever Sparkle says`() {
    updater.canCheck = true
    updates.start(info: [:])
    #expect(!updates.canCheckForUpdates)
  }

  @Test
  func `a check can be asked for once Sparkle says so`() {
    updates.start(info: Self.info)
    updater.canCheck = true
    #expect(updates.canCheckForUpdates)
  }

  @Test
  func `none can be asked for while one is running`() {
    updates.start(info: Self.info)
    updater.canCheck = true
    updater.canCheck = false
    #expect(!updates.canCheckForUpdates)
  }

  @Test
  func `asking has Sparkle check and report`() {
    updates.start(info: Self.info)
    updates.checkForUpdates()
    #expect(updater.checks == [.inBackground, .asked])
  }

  // MARK: Private

  private static let info = ["SUFeedURL": "https://example.com/appcast.xml", "SUPublicEDKey": "key"]

  private let updater: TestUpdater
  private let updates: Updates

}
