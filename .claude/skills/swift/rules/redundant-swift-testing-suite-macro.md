# redundant-swift-testing-suite-macro

**Omit the Swift Testing `@Suite` macro** unless providing configuration like `@Suite(.serialized)`. A `@Suite` macro without any arguments is redundant: `@Test` method discovery behaves the same with or without the `@Suite` macro.

```swift
import Testing

/// WRONG
@Suite
struct SpaceshipTests {
  @Test
  func `warp drive enables FTL travel`() { ... }
}

/// RIGHT
struct SpaceshipTests {
  @Test
  func `warp drive enables FTL travel`() { ... }
}

/// ALSO RIGHT: @Suite with arguments is not redundant.
@Suite(.serialized)
struct SpaceshipTests {
  @Test
  func `warp drive enables FTL travel`() { ... }
}
```
