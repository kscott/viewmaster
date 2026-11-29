# modifiers-on-same-line

**Place modifiers for a declaration on the same line as the rest of the declaration**.

```swift
// WRONG
public struct Spaceship {
  nonisolated
  public func fly() { ... }

  @MainActor
  public
  func fly() { ... }
}

// RIGHT
public struct Spaceship {
  nonisolated public func fly() { ... }

  @MainActor
  public func fly() { ... }
}
```
