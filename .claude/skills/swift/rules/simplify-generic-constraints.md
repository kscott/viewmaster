# simplify-generic-constraints

**Prefer defining simple generic constraints in the generic parameter list rather than in the where clause.**

#### Why?

Inline generic constraints (`<T: Protocol>`) are more concise and idiomatic than where clauses (`<T> where T: Protocol`) for simple protocol conformances. Using inline constraints for simple cases makes generic declarations easier to read at a glance. Where clauses are reserved for complex constraints that cannot be expressed inline, like associated type constraints (`T.Element == Star`) or concrete type equality.

```swift
// WRONG
struct SpaceshipDashboard<Left, Right>: View
  where Left: View, Right: View
{
  ...
}

extension Spaceship {
  func fly<Destination>(
    to: Destination,
    didArrive: (Destination) -> Void
  ) where Destination: PlanetaryBody {
    ...
  }
}

// RIGHT
struct SpaceshipDashboard<Left: View, Right: View>: View {
  ...
}

extension Spaceship {
  func fly<Destination: PlanetaryBody>(
    to: Destination,
    didArrive: (Destination) -> Void
  ) {
    ...
  }
}

// ALSO RIGHT: Complex constraints remain in where clause
struct Galaxy<T: Collection> where T.Element == Star {}
```
