# prefer-opaque-generic-parameters

**Prefer using opaque generic parameters (with `some`) over verbose named generic parameter syntax where possible.**

#### Why?

Opaque generic parameter syntax is significantly less verbose and thus more legible than the full named generic parameter syntax.

```swift
// WRONG
func spaceshipDashboard<WarpDriveView: View, CaptainsLogView: View>(
  warpDrive: WarpDriveView,
  captainsLog: CaptainsLogView
) -> some View {
  ...
}

func generate<Planets>(_ planets: Planets) where Planets: Collection, Planets.Element == Planet {
  ...
}

// RIGHT
func spaceshipDashboard(
  warpDrive: some View,
  captainsLog: some View
) -> some View {
  ...
}

func generate(_ planets: some Collection<Planet>) {
  ...
}

// Also fine, since there isn't an equivalent opaque parameter syntax for expressing
// that two parameters in the type signature are of the same type:
func terraform<Body: PlanetaryBody>(_ planetaryBody: Body, into terraformedBody: Body) {
  ...
}

// Also fine, since the generic parameter name is referenced in the function body so can't be removed:
func terraform<Body: PlanetaryBody>(_ planetaryBody: Body) {
  planetaryBody.generateAtmosphere(Body.idealAtmosphere)
}
```

#### `some Any`

Fully-unconstrained generic parameters are somewhat uncommon, but are equivalent to `some Any`. For example:

```swift
func assertFailure<Value>(
  _ result: Result<Value, Error>,
  file: StaticString = #filePath,
  line: UInt = #line
) {
  if case .failure(let error) = result {
    XCTFail(error.localizedDescription, file: file, line: line)
  }
}

// is equivalent to:
func assertFailure(
  _ result: Result<some Any, Error>,
  file: StaticString = #filePath,
  line: UInt = #line
) {
  if case .failure(let error) = result {
    XCTFail(error.localizedDescription, file: file, line: line)
  }
}
```

`some Any` is somewhat unintuitive, and the named generic parameter is useful in this situation to compensate for the weak type information. Because of this, prefer using named generic parameters instead of `some Any`.
