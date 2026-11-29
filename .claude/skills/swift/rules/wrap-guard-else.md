# wrap-guard-else

**Add a line break before the `else` keyword in a multi-line guard statement.** For single-line guard statements, keep the `else` keyword on the same line as the `guard` keyword. The open brace should immediately follow the `else` keyword.

```swift
// WRONG (else should be on its own line for multi-line guard statements)
guard
  let galaxy,
  galaxy.name == "Milky Way" else
{ ... }

// WRONG (else should be on the same line for single-line guard statements)
guard let galaxy
else { ... }

// RIGHT
guard
  let galaxy,
  galaxy.name == "Milky Way"
else { ... }

// RIGHT
guard let galaxy else {
  ...
}
```
