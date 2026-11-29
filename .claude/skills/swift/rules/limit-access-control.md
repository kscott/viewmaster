# limit-access-control

**Access control should be at the strictest level possible.** Prefer `public` to `open` and `private` to `fileprivate` unless you need that behavior. Avoid using `public` in `internal` types.

 

```swift
// WRONG
public struct Spaceship {
  // WRONG: `engine` is used in `extension Spaceship` below,
  // but extensions in the same file can access `private` members.
  fileprivate let engine: AntimatterEngine

  // WRONG: `hull` is not used by any other type, so `fileprivate` is unnecessary.
  fileprivate let hull: Hull

  // RIGHT: `navigation` is used in `extension Pilot` below,
  // so `fileprivate` is necessary here.
  fileprivate let navigation: SpecialRelativityNavigationService
}

extension Spaceship {
  public func blastOff() {
    engine.start()
  }
}

extension Pilot {
  public func chartCourse() {
    spaceship.navigation.course = .andromedaGalaxy
    spaceship.blastOff()
  }
}
```

```swift
// RIGHT
public struct Spaceship {
  fileprivate let navigation: SpecialRelativityNavigationService
  private let engine: AntimatterEngine
  private let hull: Hull
}

extension Spaceship {
  public func blastOff() {
    engine.start()
  }
}

extension Pilot {
  public func chartCourse() {
    spaceship.navigation.course = .andromedaGalaxy
    spaceship.blastOff()
  }
}
```

```swift
// WRONG: Public declarations in internal types are internal, not public.
class Spaceship {
  public init() { ... }
  public func travel(to planet: Planet) { ... }
}

// RIGHT
class Spaceship {
  init() { ... }
  func travel(to planet: Planet) { ... }
}
```

However, you can use `internal` access control instead of `private` access control to enable the use of the [compiler-synthesized memberwise initializer](https://swift.airbnb.tech/#omit-redundant-memberwise-init).

```swift
// ALSO RIGHT: Using `internal` access control instead of `private`
// to enable the synthesized memberwise init.
struct PlanetView: View {
  let planet: Planet
  let star: Star

  var body: some View {
    ...
  }
}
```
