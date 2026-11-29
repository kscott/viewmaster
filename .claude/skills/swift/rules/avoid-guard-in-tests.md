# avoid-guard-in-tests

**Avoid `guard` statements in unit tests**. XCTest and Swift Testing have APIs for unwrapping an optional and failing the test, which are much simpler than unwrapping the optionals yourself. Use assertions instead of guarding on boolean conditions.

```swift
import XCTest

final class SomeTestCase: XCTestCase {
  func test_something() throws {
    // WRONG:
    guard let value = optionalValue, value.matchesCondition else {
      XCTFail()
      return
    }

    // RIGHT:
    let value = try XCTUnwrap(optionalValue)
    XCTAssert(value.matchesCondition)
  }
}
```

```swift
import Testing

struct SomeTests {
  @Test
  func something() throws {
    // WRONG:
    guard let value = optionalValue, value.matchesCondition else {
      return
    }

    // RIGHT:
    let value = try #require(optionalValue)
    try #require(value.matchesCondition)
  }
}
```

The same applies to an `if` statement used like a `guard`, where the `if` is the last statement in the test:

```swift
import Testing

struct SomeTests {
  @Test
  func something() throws {
    // WRONG:
    if let value = optionalValue, value.matchesCondition {
      #expect(value.isValid)
    }

    // RIGHT:
    let value = try #require(optionalValue)
    try #require(value.matchesCondition)
    #expect(value.isValid)
  }
}
```
