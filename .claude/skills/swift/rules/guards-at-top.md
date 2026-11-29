# guards-at-top

**When validating preconditions at the start of a scope, prefer using `guard` statements over `if` statements.** This reduces nesting, and allows the compiler to verify that the `return` statement is present.

```swift
// WRONG
func land(on planet: Planet) {
  if !planet.hasAtmosphere {
    abortLanding()
    return
  }

  engine.decelerate()
}

// WRONG: Oops! forgot "return" in precondition.
func land(on planet: Planet) {
  if !planet.hasAtmosphere {
    abortLanding()
  }

  engine.decelerate()
}

// RIGHT
func land(on planet: Planet) {
  guard planet.hasAtmosphere else {
    abortLanding()
    return
  }

  engine.decelerate()
}
```
