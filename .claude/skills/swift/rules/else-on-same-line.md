# else-on-same-line

**Else statements should start on the same line as the previous condition's closing brace, unless the conditions are separated by a blank line or comments.**

```swift
// WRONG
if let galaxy {
  ...
}
else if let bigBangService {
  ...
}
else {
  ...
}

// RIGHT
if let galaxy {
  ...
} else if let bigBangService {
  ...
} else {
  ...
}

// RIGHT, because there are comments between the conditions
if let galaxy {
  ...
}
// If the galaxy hasn't been created yet, create it using the big bang service
else if let bigBangService {
  ...
}
// If the big bang service doesn't exist, fail gracefully
else {
  ...
}

// RIGHT, because there are blank lines between the conditions
if let galaxy {
  ...
}

else if let bigBangService {
  // If the galaxy hasn't been created yet, create it using the big bang service
  ...
}

else {
  // If the big bang service doesn't exist, fail gracefully
  ...
}
```
