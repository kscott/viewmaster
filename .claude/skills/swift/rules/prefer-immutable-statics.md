# prefer-immutable-statics

**Prefer immutable or computed static properties over mutable ones whenever possible.** Use stored `static let` properties or computed `static var` properties over stored `static var` properties whenever possible, as stored `static var` properties are global mutable state.

#### Why?

Global mutable state increases complexity and makes it harder to reason about the behavior of applications. It should be avoided when possible.

```swift
// WRONG
enum Fonts {
  static var title = UIFont(...)
}

// RIGHT
enum Fonts {
  static let title = UIFont(...)
}
```

```swift
// WRONG
struct FeatureState {
  var count: Int

  static var initial = FeatureState(count: 0)
}

// RIGHT
struct FeatureState {
  var count: Int

  static var initial: FeatureState {
    // Vend static properties that are cheap to compute
    FeatureState(count: 0)
  }
}
```
