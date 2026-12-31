import Foundation
import Network
import Testing

/// Stands in for a slow web server: on this Mac only, it takes requests and answers none until it's told to.
@MainActor
final class SilentServer {

  // MARK: Lifecycle

  init() async throws {
    let parameters = NWParameters.tcp
    parameters.requiredInterfaceType = .loopback
    listener = try NWListener(using: parameters)

    // Everything comes on the main queue, where the listener was started.
    listener.newConnectionHandler = { [weak self] connection in
      connection.start(queue: .main)

      connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { request, _, _, _ in
        if request != nil {
          MainActor.assumeIsolated { self?.didAsk(on: connection) }
        }
      }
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

  /// Sends this drawing to everyone waiting.
  func answer(withDrawing svg: String) {
    let head = "HTTP/1.1 200 OK\r\nContent-Type: image/svg+xml\r\nContent-Length: \(svg.utf8.count)\r\nConnection: close\r\n\r\n"

    for connection in waiting {
      connection.send(content: Data((head + svg).utf8), isComplete: true, completion: .idempotent)
    }
  }

  // MARK: Private

  /// Kept, so the requests wait rather than fail.
  private var waiting = [NWConnection]()

  private let listener: NWListener

  private func didAsk(on connection: NWConnection) {
    waiting.append(connection)
  }

}
