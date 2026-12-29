import Foundation
import Observation
import ViewmasterCore
@preconcurrency import Sparkle

/// The app's updater: starts Sparkle when the bundle is set up for it, checks once at launch, and
/// tells the menu whether a check can run now. Sparkle's own windows do the asking and reporting.
@MainActor
@Observable
final class Updates {

  // MARK: Lifecycle

  /// `makeController` starts Sparkle, which can show alerts and goes to the network; a test gives one
  /// that does neither.
  init(makeController: @escaping () -> SPUStandardUpdaterController = {
    SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
  }) {
    self.makeController = makeController
  }

  // MARK: Internal

  /// False until the updater starts, and while a check is already running.
  private(set) var canCheckForUpdates = false

  /// Starts the updater if the bundle has a feed and key (`UpdaterSetup`), then checks in the
  /// background: Sparkle's schedule alone waits out its interval and skips launch (research R7).
  func start(info: [String: Any]) {
    guard UpdaterSetup(info: info) == .start else {
      return
    }

    let controller = makeController()
    self.controller = controller

    // Sparkle changes this on the main thread; its updater is main-actor in Swift.
    canCheckObservation = controller.updater.observe(\.canCheckForUpdates, options: [.initial, .new]) { [weak self] updater, _ in
      MainActor.assumeIsolated {
        self?.canCheckForUpdates = updater.canCheckForUpdates
      }
    }

    controller.updater.checkForUpdatesInBackground()
  }

  /// Check for Updates…: Sparkle shows what it found, including a failure (FR-007).
  func checkForUpdates() {
    controller?.checkForUpdates(nil)
  }

  // MARK: Private

  @ObservationIgnored private let makeController: () -> SPUStandardUpdaterController
  @ObservationIgnored private var controller: SPUStandardUpdaterController?
  @ObservationIgnored private var canCheckObservation: NSKeyValueObservation?

}
