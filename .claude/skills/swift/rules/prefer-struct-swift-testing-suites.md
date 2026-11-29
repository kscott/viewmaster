# prefer-struct-swift-testing-suites

**Prefer defining Swift Testing suites as `struct`s.** Swift Testing instantiates the suite type once per test case, so suites rarely need reference semantics. Apple's [Swift Testing documentation](https://developer.apple.com/documentation/testing/organizingtests) uses a `struct` for every suite it shows.

```swift
import Testing

// WRONG
final class SpaceshipTests {
  @Test
  func `warp drive enables FTL travel`() { ... }
}

// RIGHT
struct SpaceshipTests {
  @Test
  func `warp drive enables FTL travel`() { ... }
}
```
