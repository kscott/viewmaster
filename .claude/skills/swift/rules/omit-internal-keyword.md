# omit-internal-keyword

**Omit the `internal` keyword** when defining types, properties, or functions with an internal access control level.

```swift
// WRONG
internal class Spaceship {
  internal init() { ... }
  internal func travel(to planet: Planet) { ... }
}

// RIGHT, because internal access control is implied if no other access control level is specified.
class Spaceship {
  init() { ... }
  func travel(to planet: Planet) { ... }
}
```
