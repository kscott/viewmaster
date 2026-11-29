# mark-types-and-extensions

**Each type and extension which implements a conformance should be preceded by a `MARK` comment.**
- Types should be preceded by a `// MARK: - TypeName` comment.
- Extensions that add a conformance should be preceded by a `// MARK: - TypeName + ProtocolName` comment.
- Extensions that immediately follow the type being extended should omit that type's name and instead use `// MARK: ProtocolName`.
- If there is only one type or extension in a file, the `MARK` comment can be omitted.
- If the extension in question is empty (e.g. has no declarations in its body), the `MARK` comment can be omitted.
- For extensions that do not add new conformances, consider adding a `MARK` with a descriptive comment.

```swift
// MARK: - GalaxyView

final class GalaxyView: UIView { ... }

// MARK: ContentConfigurableView

extension GalaxyView: ContentConfigurableView { ... }

// MARK: - Galaxy + SpaceThing, NamedObject

extension Galaxy: SpaceThing, NamedObject { ... }
```
