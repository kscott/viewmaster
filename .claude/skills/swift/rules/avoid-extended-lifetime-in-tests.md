# avoid-extended-lifetime-in-tests

**Avoid using `withExtendedLifetime` in unit tests**. It usually has no effect on runtime behavior, since a variable declared in a function scope is never deallocated before the end of that scope. `withExtendedLifetime` is permitted in cases where the variable would otherwise cause an "unused variable" warning.

```swift
// WRONG
@Test
func `telescope tracks target`() {
  let observatory = Observatory()
  let telescope = observatory.veryLargeTelescope()

  telescope.track(.mars)
  #expect(telescope.isTracking)

  // Ensure the observatory isn't deallocated before we finish our observation
  withExtendedLifetime(observatory) { }

  // Also wrong / redundant: underscored assignment is often used for the same purpose as `withExtendedLifetime`
  _ = observatory
}

// RIGHT
@Test
func `telescope tracks target`() {
  let observatory = Observatory()
  let telescope = observatory.veryLargeTelescope()

  telescope.track(.mars)
  #expect(telescope.isTracking)
}

// ALSO RIGHT. Without `withExtendedLifetime`, `cancellable` would cause an "unused variable" warning.
@Test
func `telescope publishes target updates`() {
  let telescope = Telescope()
  var publishedTarget: Planet?
  let cancellable = telescope.targetPublisher.sink { publishedTarget = $0 }

  telescope.track(.mars)
  #expect(publishedTarget == .mars)

  withExtendedLifetime(cancellable) { }
}
```
