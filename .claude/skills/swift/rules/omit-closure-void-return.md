# omit-closure-void-return

**Omit `Void` return types from closure expressions.**

```swift
// WRONG
someAsyncThing() { argument -> Void in
  ...
}

// RIGHT
someAsyncThing() { argument in
  ...
}
```
