# colon-spacing

**Colons should always be followed by a space, but not preceded by a space**.

```swift
// WRONG
let planet:CelestialObject = sun.planets[0]
let planet : CelestialObject = sun.planets[0]

// RIGHT
let planet: CelestialObject = sun.planets[0]
```

```swift
// WRONG
class Planet : CelestialObject {
  ...
}

// RIGHT
class Planet: CelestialObject {
  ...
}
```

```swift
// WRONG
let moons: [Planet : Moon] = [
  mercury : [],
  venus : [],
  earth : [theMoon],
  mars : [phobos,deimos],
]

// RIGHT
let moons: [Planet: Moon] = [
  mercury: [],
  venus: [],
  earth: [theMoon],
  mars: [phobos,deimos],
]
```
