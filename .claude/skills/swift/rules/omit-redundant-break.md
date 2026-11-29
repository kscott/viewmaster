# omit-redundant-break

**Omit redundant `break` statements in switch cases.**

#### Why?

Swift automatically breaks out of a switch case after executing its code, so explicit `break` statements are usually unnecessary and add visual clutter.

```swift
// WRONG
switch spaceship.warpDriveState {
case .engaged:
  navigator.engageWarpDrive()
  break
case .disengaged:
  navigator.disengageWarpDrive()
  break
}

// RIGHT
switch spaceship.warpDriveState {
case .engaged:
  navigator.engageWarpDrive()
case .disengaged:
  navigator.disengageWarpDrive()
}
```
