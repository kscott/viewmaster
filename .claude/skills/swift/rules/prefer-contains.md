# prefer-contains

**Prefer using `contains` over `filter(_:).isEmpty`, `first(where:) != nil`, and `range(of:) != nil`**.

#### Why?

Each of these patterns builds or finds something only to discard it and test for membership. `contains` expresses that membership check directly, short-circuits at the first match, and reads more clearly. The negated forms (`== nil`, or a `!`-prefixed `.isEmpty`) reconcile to `!contains` / `contains`.

```swift
// WRONG
if messages.filter({ $0.isUnread }).isEmpty { ... }
let hasUnread = !messages.filter { $0.isUnread }.isEmpty
if items.first(where: { $0.isActive }) != nil { ... }
if items.firstIndex(where: { $0.isActive }) == nil { ... }
if text.range(of: "needle") != nil { ... }

// RIGHT
if !messages.contains(where: { $0.isUnread }) { ... }
let hasUnread = messages.contains(where: { $0.isUnread })
if items.contains(where: { $0.isActive }) { ... }
if !items.contains(where: { $0.isActive }) { ... }
if text.contains("needle") { ... }
```
