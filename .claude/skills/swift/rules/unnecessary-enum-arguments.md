# unnecessary-enum-arguments

**Omit enum associated values from case statements when all arguments are unlabeled.**

```swift
// WRONG
if case .done(_) = result { ... }

switch animal {
case .dog(_, _, _):
  ...
}

// RIGHT
if case .done = result { ... }

switch animal {
case .dog:
  ...
}
```
