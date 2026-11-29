# past-tense-events

**Event-handling functions should be named like past-tense sentences** (e.g. `didTap`, not `handleTap`). The subject can be omitted if it's not needed for clarity.

```swift
// WRONG
class ExperiencesViewController {

  private func handleBookButtonTap() {
    ...
  }

  private func modelChanged() {
    ...
  }
}

// RIGHT
class ExperiencesViewController {

  private func didTapBookButton() {
    ...
  }

  private func modelDidChange() {
    ...
  }
}
```
