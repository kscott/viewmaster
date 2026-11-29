# newline-between-scope-siblings

**Declarations that include scopes spanning multiple lines should be separated from adjacent declarations in the same scope by a newline.** Insert a single blank line between multi-line scoped declarations (e.g. types, extensions, functions, computed properties, etc.) and other declarations at the same indentation level.

#### Why?

Dividing scoped declarations from other declarations at the same scope visually separates them, making adjacent declarations easier to differentiate from the scoped declaration.

```swift
// WRONG
struct SolarSystem {
  var numberOfPlanets: Int {
    ...
  }
  func distance(to: SolarSystem) -> AstronomicalUnit {
    ...
  }
}
struct Galaxy {
  func distance(to: Galaxy) -> AstronomicalUnit {
    ...
  }
  func contains(_ solarSystem: SolarSystem) -> Bool {
    ...
  }
}

// RIGHT
struct SolarSystem {
  var numberOfPlanets: Int {
    ...
  }

  func distance(to: SolarSystem) -> AstronomicalUnit {
    ...
  }
}

struct Galaxy {
  func distance(to: Galaxy) -> AstronomicalUnit {
    ...
  }

  func contains(_ solarSystem: SolarSystem) -> Bool {
    ...
  }
}
```
