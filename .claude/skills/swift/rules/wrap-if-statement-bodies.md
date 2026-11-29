# wrap-if-statement-bodies

**Wrap `if` statement and `if` expression bodies onto multiple lines.**

 

```swift
// WRONG
if treatPlutoAsPlanet { planets.append(.pluto) }

let moonName = if let moon = planet.moon { moon.name } else { "none" }

// RIGHT
if treatPlutoAsPlanet {
  planets.append(.pluto)
}

let moonName =
  if let moon = planet.moon {
    moon.name
  } else {
    "none"
  }
```
