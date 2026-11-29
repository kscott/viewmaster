# avoid-force-unwrap-in-tests

**Avoid force-unwrapping in unit tests**. Force-unwrapping (`!`) will crash your test suite. Use safe alternatives like `try XCTUnwrap` or `try #require`, which will throw an error instead, or standard optional unwrapping (`?`).

```swift
import XCTest

final class SpaceshipTests: XCTestCase {
  // WRONG
  func testCanLaunchSpaceship() {
    let spaceship = (dependencies!.shipyardService as! DefaultShipyardService).build()
    spaceship.engine!.prepare()
    spaceship.launch(to: nearestPlanet()!)

    XCTAssertTrue(spaceship.hasLaunched)
    XCTAssertEqual(spaceship.destination! as! Planet, nearestPlanet())
  }

  // RIGHT
  func testCanLaunchSpaceship() throws {
    let spaceship = try XCTUnwrap((dependencies?.shipyardService as? DefaultShipyardService)?.build())
    spaceship.engine?.prepare()
    spaceship.launch(to: try XCTUnwrap(nearestPlanet()))

    XCTAssertTrue(spaceship.hasLaunched)
    XCTAssertEqual(spaceship.destination as? Planet, nearestPlanet())
  }
}
```

```swift
import Testing

struct SpaceshipTests {
  // WRONG
  @Test
  func canLaunchSpaceship() {
    let spaceship = (dependencies!.shipyardService as! DefaultShipyardService).build()
    spaceship.engine!.prepare()
    spaceship.launch(to: nearestPlanet()!)

    #expect(spaceship.hasLaunched)
    #expect((spaceship.destination! as! Planet) == nearestPlanet())
  }

  // RIGHT
  @Test
  func canLaunchSpaceship() throws {
    let spaceship = try #require((dependencies?.shipyardService as? DefaultShipyardService)?.build())
    spaceship.engine?.prepare()
    spaceship.launch(to: try #require(nearestPlanet()))

    #expect(spaceship.hasLaunched)
    #expect((spaceship.destination as? Planet) == nearestPlanet())
  }
}
```
