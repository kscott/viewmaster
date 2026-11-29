# omit-function-void-return

**Omit `Void` return types from function definitions.**

```swift
// WRONG
func doSomething() -> Void {
  ...
}

// RIGHT
func doSomething() {
  ...
}
```
