import Sparkle

// MARK: - TestUpdater

/// Sparkle's updater, never started, so it shows nothing and stays off the network. It records the checks
/// it's asked for.
final class TestUpdater: SPUUpdater {

  // MARK: Lifecycle

  convenience init() {
    self.init(
      hostBundle: .main,
      applicationBundle: .main,
      userDriver: SPUStandardUserDriver(hostBundle: .main, delegate: nil),
      delegate: nil,
    )
  }

  // MARK: Internal

  enum Check {
    case inBackground
    case asked
  }

  var checks = [Check]()

  /// Whether a check can run now, told to whoever is watching as Sparkle tells them.
  var canCheck = false {
    willSet { willChangeValue(for: \.canCheckForUpdates) }
    didSet { didChangeValue(for: \.canCheckForUpdates) }
  }

  override var canCheckForUpdates: Bool {
    canCheck
  }

  override func checkForUpdatesInBackground() {
    checks.append(.inBackground)
  }

}

// MARK: - TestUpdaterController

final class TestUpdaterController: SPUStandardUpdaterController {

  // MARK: Lifecycle

  convenience init(_ updater: TestUpdater) {
    self.init(startingUpdater: false, updaterDelegate: nil, userDriverDelegate: nil)
    testUpdater = updater
  }

  // MARK: Internal

  override var updater: SPUUpdater {
    testUpdater ?? super.updater
  }

  override func checkForUpdates(_: Any?) {
    testUpdater?.checks.append(.asked)
  }

  // MARK: Private

  private var testUpdater: TestUpdater?

}
