# prefer-bound-generic-extension-shorthand

**When extending bound generic types, prefer using generic bracket syntax (`extension Collection<Planet>`), or sugared syntax for applicable standard library types (`extension [Planet]`) instead of generic type constraints.**

```swift
// WRONG
extension Array where Element == Star { ... }
extension Optional where Wrapped == Spaceship { ... }
extension Dictionary where Key == Moon, Element == Planet { ... }
extension Collection where Element == Universe { ... }
extension StateStore where State == SpaceshipState, Action == SpaceshipAction { ... }

// RIGHT
extension [Star] { ... }
extension Spaceship? { ... }
extension [Moon: Planet] { ... }
extension Collection<Universe> { ... }
extension StateStore<SpaceshipState, SpaceshipAction> { ... }

// ALSO RIGHT. There are multiple types that could satisfy this constraint
// (e.g. [Planet], [Moon]), so this is not a "bound generic type" and isn't
// eligible for the generic bracket syntax.
extension Array where Element: PlanetaryBody { }
```
