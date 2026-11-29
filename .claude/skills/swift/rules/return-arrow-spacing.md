# return-arrow-spacing

**Place a space on either side of a return arrow for readability.**

```swift
// WRONG
func doSomething()->String {
  ...
}

// RIGHT
func doSomething() -> String {
  ...
}
```

```swift
// WRONG
func doSomething(completion: ()->Void) {
  ...
}

// RIGHT
func doSomething(completion: () -> Void) {
  ...
}
```
