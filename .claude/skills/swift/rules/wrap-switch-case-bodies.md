# wrap-switch-case-bodies

**Wrap switch case bodies onto multiple lines.**

#### Examples

```swift
// WRONG
func planets(of type: PlanetType) -> [Planet] {
  switch type {
  case .terrestrial: [.mercury, .venus, .earth, .mars]
  case .gasGiant: [.jupiter, .saturn, .uranus, .neptune]
  }
}

// RIGHT
func planets(of type: PlanetType) -> [Planet] {
  switch type {
  case .terrestrial:
    [.mercury, .venus, .earth, .mars]
  case .gasGiant:
    [.jupiter, .saturn, .uranus, .neptune]
  }
}
```
