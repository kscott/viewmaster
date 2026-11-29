# avoid-redundant-expectation-comments

- **In Swift Testing, avoid expectation message strings that trivially restate the expectation condition without adding additional context.** Unlike `XCTAssert`, the Swift Testing `#expect` macro generates detailed failure messages that include the expectation condition.

```swift
// WRONG: Trivially restates what #expect already reports in failure output
@Test
func `engaging warp drive accelerates ship beyond light speed`() {
  spaceship.engageWarpDrive()
  #expect(spaceship.isWarpDriveActive, "Warp drive should be active")
  #expect(spaceship.speed > lightSpeed, "Speed should be greater than light speed")
}
```
