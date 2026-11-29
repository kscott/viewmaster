# modifier-order

**Use consistent ordering for modifiers.** Access modifiers like `public` and `private` come before other modifiers like `final` or `static`.

```swift
// WRONG
final public class Spaceship {}
```

```swift
// RIGHT
public final class Spaceship {}
```
