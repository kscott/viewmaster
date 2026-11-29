# optional-nil-check

**Check for nil rather than using optional binding if you don't need to use the value.**

#### Why?

Checking for nil makes it immediately clear what the intent of the statement is. Optional binding is less explicit.

```swift
var thing: Thing?

// WRONG
if let _ = thing {
  doThing()
}

// RIGHT
if thing != nil {
  doThing()
}
```
