# multi-line-conditions

**Multi-line conditional statements should break after the leading keyword.** Indent each individual statement by [2 spaces](https://swift.airbnb.tech/#spaces-over-tabs).

#### Why?

Breaking after the leading keyword resets indentation to the standard [2-space grid](https://swift.airbnb.tech/#spaces-over-tabs),
which helps avoid fighting Xcode's <kbd>^</kbd> + <kbd>I</kbd> indentation behavior.

```swift
// WRONG
if let galaxy,
  galaxy.name == "Milky Way" // Indenting by two spaces fights Xcode's ^+I indentation behavior
{ ... }

// WRONG
guard let galaxy,
      galaxy.name == "Milky Way" // Variable width indentation (6 spaces)
else { ... }

// WRONG
guard let earth = universe.find(
  .planet,
  named: "Earth"),
  earth.isHabitable // Blends in with previous condition's method arguments
else { ... }

// RIGHT
if
  let galaxy,
  galaxy.name == "Milky Way"
{ ... }

// RIGHT
guard
  let galaxy,
  galaxy.name == "Milky Way"
else { ... }

// RIGHT
guard
  let earth = universe.find(
    .planet,
    named: "Earth"),
  earth.isHabitable
else { ... }

// RIGHT
if let galaxy {
  ...
}

// RIGHT
guard let galaxy else {
  ...
}
```
