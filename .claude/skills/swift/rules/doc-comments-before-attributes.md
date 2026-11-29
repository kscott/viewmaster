# doc-comments-before-attributes

**Place doc comments for a declaration before any attributes or modifiers.**

```swift
// WRONG

@MainActor
/// A spacecraft with everything you need to explore the universe.
struct Spaceship { ... }

public
/// A spacecraft with everything you need to explore the universe.
struct Spaceship { ... }

// RIGHT

/// A spacecraft with everything you need to explore the universe.
@MainActor
struct Spaceship { ... }

/// A spacecraft with everything you need to explore the universe.
public struct Spaceship { ... }
```
