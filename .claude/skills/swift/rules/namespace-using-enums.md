# namespace-using-enums

**Use caseless `enum`s for organizing `public` or `internal` constants and functions into namespaces.**

- Avoid creating non-namespaced global constants and functions.
- Feel free to nest namespaces where it adds clarity.
- `private` globals are permitted, since they are scoped to a single file and do not pollute the global namespace. Consider placing private globals in an `enum` namespace to match the guidelines for other declaration types.

#### Why?

Caseless `enum`s work well as namespaces because they cannot be instantiated, which matches their intent.

```swift
// WRONG
struct Environment {
  static let earthGravity = 9.8
  static let moonGravity = 1.6
}

// WRONG
struct Environment {

  struct Earth {
    static let gravity = 9.8
  }

  struct Moon {
    static let gravity = 1.6
  }
}

// RIGHT
enum Environment {

  enum Earth {
    static let gravity = 9.8
  }

  enum Moon {
    static let gravity = 1.6
  }
}
```
