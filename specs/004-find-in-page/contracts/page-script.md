# Page script: `find.js`

Called by `FindScript`. It looks and paints; Core decides what to look for and which match is next.

| Call | Does | Gives back |
|---|---|---|
| `viewmasterFind.search(source, flags, marks)` | Finds every match; highlights them if `marks` | `count`; `firstOnScreen`, the first at or below the top of what's on screen; `selected`, the one that's selected, or null |
| `viewmasterFind.show(at, scrolls)` | Makes that match current; with `scrolls`, brings it into view if it isn't | nothing |
| `viewmasterFind.select(at)` | Selects that match and brings it into view (⌘G with the bar closed) | nothing |
| `viewmasterFind.selectedText()` | Nothing to the page (⌘E) | what's selected |
| `viewmasterFind.clear()` | Removes the highlights | nothing |
| `viewmasterFind.pageChanged()` | Drops the text index after an update in place | nothing |
| `viewmasterFind.showSelection()` | Scrolls to the selection (⌘J) | nothing |

It posts `viewmasterSelection` with whether anything is selected, when that changes.

- It looks in text the page shows; script, style and hidden text are skipped.
- Text in one block reads as one run, so formatting doesn't break a match. Two blocks never join
  into one.
- It adds and changes no elements.
