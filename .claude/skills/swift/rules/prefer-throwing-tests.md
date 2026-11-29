# prefer-throwing-tests

**Prefer throwing tests to `try!`**. `try!` will crash your test suite like a force-unwrapped optional. XCTest and Swift Testing support throwing test methods, so use that instead.

```swift
import XCTest

final class SomeTestCase: XCTestCase {
  // WRONG
  func test_something() {
    try! Something().doSomething()
  }

  // RIGHT
  func test_something() throws {
    try Something().doSomething()
  }
}
```

```swift
import Testing

struct SomeTests {
  // WRONG
  @Test
  func something() {
    try! Something().doSomething()
  }

  // RIGHT
  @Test
  func something() throws {
    try Something().doSomething()
  }
}
```
