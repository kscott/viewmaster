# prefer-content-builder

**Prefer `@ContentBuilder` over `@ViewBuilder`.**

```swift
// WRONG
@ViewBuilder
var telemetry: some View {
  Text("Altitude")
  Text("Velocity")
}

// RIGHT
@ContentBuilder
var telemetry: some View {
  Text("Altitude")
  Text("Velocity")
}
```
