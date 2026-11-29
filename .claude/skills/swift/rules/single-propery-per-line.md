# single-propery-per-line

**Only define a single property or enum case per line.**

 

#### Why?
- Declarations that define a single property are much more common, and more idiomatic.
- Only using the standard form of property declarations makes it easier to write and maintain tools that operate on source code, like macros, lint rules, and code autocorrect.

```swift
// WRONG
let mercury, venus: Planet

let earth = planets[2], mars = planets[3]

let (jupiter, saturn) = (planets[4], planets[5])

enum IceGiants {
  case neptune, uranus
}

// RIGHT
let mercury: Planet
let venus: Planet

let earth = planets[2]
let mars = planets[3]

let jupiter = planets[4]
let saturn = planets[5]

enum IceGiants {
  case neptune
  case uranus
}

// ALSO RIGHT: Tuple destructing is fine for values like function call results.
let (ceres, pluto) = findAndClassifyDwarfPlanets()
```
