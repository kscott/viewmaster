# trailing-commas

**Add a trailing comma after the last element of multi-line, multi-element comma-separated lists.** This includes arrays, dictionaries, function declarations, function calls, etc. Don't include a trailing comma if the list spans only a single line, or contains only a single element.

```swift
// WRONG
let terrestrialPlanets = [
  mercury,
  venus,
  earth,
  mars
]

func buildSolarSystem(
  innerPlanets: [Planet],
  outerPlanets: [Planet]
) { ... }

buildSolarSystem(
  innerPlanets: terrestrialPlanets,
  outerPlanets: gasGiants
)

// RIGHT
let terrestrialPlanets = [
  mercury,
  venus,
  earth,
  mars,
]

func buildSolarSystem(
  innerPlanets: [Planet],
  outerPlanets: [Planet],
) { ... }

buildSolarSystem(
  innerPlanets: terrestrialPlanets,
  outerPlanets: gasGiants,
)
```

```swift
// WRONG: Omit the trailing comma in single-element lists.
let planetsWithLife = [
  earth,
]

func buildSolarSystem(
  _ planets: [Planet],
)

buildSolarSystem(
  terrestrialPlanets + gasGiants,
)

// RIGHT
let planetsWithLife = [
  earth
]

func buildSolarSystem(
  _ planets: [Planet]
) { ... }

buildSolarSystem(
  terrestrialPlanets + gasGiants
)
```
