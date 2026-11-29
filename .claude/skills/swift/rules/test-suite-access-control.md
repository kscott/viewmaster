# test-suite-access-control

**In test suites, test cases should be `internal`, and helper methods and properties should be `private`**.

#### Why?

Test suites and test cases don't need to be `public` to be picked up by XCTest / Swift Testing, so should be `internal`.

Helpers and stored properties should be `private` since they are not accessed outside of the test suite.

```swift
import Testing

// WRONG
struct SpaceshipTests {
  let spaceship = Spaceship()

  func launchSpaceship() {
    spaceship.launch()
  }

  @Test
  func spaceshipCanLaunch() {
    launchSpaceship()
    #expect(spaceship.hasLaunched)
  }
}

// RIGHT
struct SpaceshipTests {

  // MARK: Internal

  @Test
  func spaceshipCanLaunch() {
    launchSpaceship()
    #expect(spaceship.hasLaunched)
  }

  // MARK: Private

  private let spaceship = Spaceship()

  private func launchSpaceship() {
    spaceship.launch()
  }

}
```

```swift
import XCTest

// WRONG
final class SpaceshipTests: XCTestCase {
  let spaceship = Spaceship()

  func launchSpaceship() {
    spaceship.launch()
  }

  func testSpaceshipCanLaunch() {
    launchSpaceship()
    XCTAssertTrue(spaceship.hasLaunched)
  }
}

// RIGHT
final class SpaceshipTests: XCTestCase {

  // MARK: Internal

  func testSpaceshipCanLaunch() {
    launchSpaceship()
    XCTAssertTrue(spaceship.hasLaunched)
  }

  // MARK: Private

  private let spaceship = Spaceship()

  private func launchSpaceship() {
    spaceship.launch()
  }

}
```
