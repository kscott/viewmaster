# prefer-if-let-shorthand

**When unwrapping an optional, prefer reusing the existing identifier rather than introducing a new one.** However, it's fine to introduce a new name when doing so improves clarity at the use site.

#### Why?

Following the rationale in [SE-0345](https://github.com/apple/swift-evolution/blob/main/proposals/0345-if-let-shorthand.md), this shorthand syntax removes unnecessary boilerplate while retaining clarity. Reusing the optional's existing name, rather than introducing a new identifier for the unwrapped value, reduces cognitive load by avoiding introducing new variable names for the same object.

A binding that reuses the same name (like `let galaxy = galaxy` or `guard let self = self`) is always redundant and should use the shorthand syntax:

```swift
// WRONG
if
  let galaxy = galaxy,
  galaxy.name == "Milky Way"
{ ... }

guard let self = self else { ... }

// RIGHT
if
  let galaxy,
  galaxy.name == "Milky Way"
{ ... }

guard let self else { ... }
```

```swift
// PREFERRED
if let spaceship {
  launch(spaceship)
}

// LESS PREFERRED
if let ship = spaceship {
  launch(ship)
}
```

It's fine to introduce a new name, however, when doing so improves clarity at the use site:

```swift
// ALSO RIGHT
if let destination = pendingDestination {
  spaceship.travel(to: destination)
}
```
