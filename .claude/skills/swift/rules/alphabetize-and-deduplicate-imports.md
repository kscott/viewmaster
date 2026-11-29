# alphabetize-and-deduplicate-imports

**Alphabetize and deduplicate module imports within a file.** Place all imports at the top of the file below the header comments. Add a single empty line before the first import and after the last import. Sort imports with attributes like `@testable` and `@_spi` last, alphabetized by the attribute name.

 

#### Why?
- A standard organization method helps engineers more quickly determine which modules a file depends on.
- Duplicated import statements have no effect and should be removed for clarity.

```swift
// WRONG

// Copyright © 2026 Airbnb. All rights reserved.

import SolarSystemFeature
import GalaxyUI
import GalaxyUI
import OrbitService

import Foundation

// RIGHT

// Copyright © 2026 Airbnb. All rights reserved.

import Foundation
import GalaxyUI
import OrbitService
import SolarSystemFeature
```

```swift
// WRONG

import Foundation
@testable import OrbitService
import SolarSystemFeature
@_spi(Internal) import GalaxyUI
import Testing

// RIGHT

import Foundation
import SolarSystemFeature
import Testing
@_spi(Internal) import GalaxyUI
@testable import OrbitService
```
