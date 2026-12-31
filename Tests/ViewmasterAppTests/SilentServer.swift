import Network
import Testing

/// Stands in for a slow web server: on this Mac only, it takes requests and never answers one.
@MainActor
final class SilentServer {

  // MARK: Lifecycle

  init() async throws {
    let parameters = NWParameters.tcp
    parameters.requiredInterfaceType = .loopback
    listener = try NWListener(using: parameters)

    listener.newConnectionHandler = { [weak self] connection in
      connection.start(queue: .main)

      // The listener was started on the main queue.
      MainActor.assumeIsolated { self?.waiting.append(connection) }
    }

    listener.start(queue: .main)
    try await Wait.until { listener.port.map { $0.rawValue > 0 } == true }
  }

  deinit {
    listener.cancel()
  }

  // MARK: Internal

  /// Whether anything was asked for.
  var wasAsked: Bool {
    !waiting.isEmpty
  }

  func address(of name: String) throws -> String {
    try "http://127.0.0.1:\(#require(listener.port).rawValue)/\(name)"
  }

  // MARK: Private

  /// Kept, so the requests wait rather than fail.
  private var waiting = [NWConnection]()

  private let listener: NWListener

}
