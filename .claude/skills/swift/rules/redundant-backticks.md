# redundant-backticks

**Omit backticks around identifiers unless required by the language.**

#### Why?

Backticks are only required when escaping a keyword that would otherwise be invalid in that position. Many Swift keywords are contextual and are allowed as identifiers.

```swift
// WRONG
func travel(to planet: Planet, orbit: Orbit = .`default`) { ... }

// RIGHT
func travel(to planet: Planet, orbit: Orbit = .default) { ... }
```

Backticks are required, however, when declaring an enum case named after a keyword:

```swift
// ALSO RIGHT
enum Orbit {
  case `default`
  case geostationary
}
```
