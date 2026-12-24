# Page script: `find.js`

Called by `PageFinder`. It looks and paints; Core decides what to look for and which match is next.

| Call | Does | Gives back |
|---|---|---|
| `viewmasterFind.search(pattern)` | Finds every match, highlights them | how many, and which is the first at or below the top of what's on screen |
| `viewmasterFind.show(index)` | Makes that match current; scrolls to it only if it's out of view | nothing |
| `viewmasterFind.clear()` | Removes the highlights | nothing |
| `viewmasterFind.pageChanged()` | Drops the text index after an update in place | nothing |
| `viewmasterFind.showSelection()` | Scrolls to the selection (⌘J) | nothing |

It posts `viewmasterSelection` with whether anything is selected, when that changes.

- It looks in text the page shows; script, style and hidden text are skipped.
- Text in one block reads as one run, so formatting doesn't break a match. Two blocks never join
  into one.
- It adds and changes no elements.
