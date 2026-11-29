# remove-redundant-effects-in-tests

**Remove redundant `throws` and `async` effects from test cases**. If a test case doesn't throw any errors, or doesn't `await` any `async` method calls, then `throws` and `async` are redundant.

 

```swift
import XCTest

final class PlanetTests: XCTestCase {
  // WRONG
  func test_habitability() async throws {
    XCTAssertTrue(earth.isHabitable)
    XCTAssertFalse(mars.isHabitable)
  }

  // RIGHT
  func test_habitability() {
    XCTAssertTrue(earth.isHabitable)
    XCTAssertFalse(mars.isHabitable)
  }
}
```

```swift
import Testing

struct PlanetTests {
  // WRONG
  @Test
  func habitability() async throws {
    #expect(earth.isHabitable)
    #expect(!mars.isHabitable)
  }

  // RIGHT
  @Test
  func habitability() {
    #expect(earth.isHabitable)
    #expect(!mars.isHabitable)
  }
}
```
