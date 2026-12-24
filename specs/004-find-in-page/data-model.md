# Data model: find in the page

Values in `ViewmasterCore`. None is stored on disk.

## FindOptions

| Field | Values | Default |
|---|---|---|
| `ignoresCase` | on, off | on |
| `wrapsAround` | on, off | on |
| `match` | contains, starts with, full word | contains |

Goes back to the default when the bar closes (FR-013).

## FindPattern

Made from the search text and `FindOptions`. Holds the expression's source and flags. Empty text
makes none.

## FindPosition

| Field | Meaning |
|---|---|
| `count` | how many matches the page has |
| `current` | which one is current; none when `count` is zero |

- A step forward or back moves by one. At an end it goes on from the other end, or stays put with
  Wrap Around off.
- In words: "3 of 5", or "Not found".
- After the note changes on disk, the current match keeps its number, or becomes the last one if
  there are now fewer.

## RecentSearches

A list of texts, latest first. Adding one already there, in any case, moves it to the top in its new
spelling. Empty text isn't added. Clearing empties it.

## One window's search (`PageFinder`, in the app)

| State | Options | Highlights | Leaves by |
|---|---|---|---|
| Closed | defaults | none, except after ⌘G | ⌘F → Open |
| Open | as he set them | every match | Esc, Done, another document, no page → Closed |

Typing, a change of option, a step and an update on disk all stay in Open. ⌘F in Open goes back to
the search field.
