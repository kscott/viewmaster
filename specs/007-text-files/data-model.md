# Data model: Text files

## FileKind

How a file is shown, by its name alone.

| Case | Files |
|---|---|
| `markdown` | As now |
| `delimited` | `.csv`, `.tsv` |
| `source(language)` | Code, configuration and scripts by extension; `Makefile`, `Brewfile` and other known names |
| `plainText` | `.txt`, `.log`; `LICENSE`, `README`, `VERSION` and the like |
| `picture` | `.svg` |
| `undetermined` | No extension and no known name: its contents decide |
| `pdf`, `other` | Not shown by this feature. HTML is `other` until #112 |

- Names and extensions match in any capitals.
- A symlink's kind is its target's.

## SourceLanguage

- The name highlight.js knows it by, and whether long lines wrap: only Markdown's do.
- From a first line starting with `#!`: Python, Ruby, JavaScript, Perl or shell, by the program it names. An unknown one is
  shell.

## PageID

- `item`: the path of what's selected. `form`: `page` or `source`.
- Two pages with the same ID are the same document: the newer one updates in place.
- The scroll place, the trail and live update go by it.

## RenderedPage

- Gains its `id`, and whether it has text whose size can change.

## PaneProblem

New kinds: the file is empty, it's too big to show, it isn't a picture that can be drawn (with the line), and its page
stopped working.

## A page's note

A line above the text, from Core: why there are no colors, no table or no rendered note. It's part of the page, so it
shows with the status bar hidden.

## Pane request

| State | What he sees |
|---|---|
| Asked, under half a second | The page he was on |
| Asked, longer | The spinner |
| Page loaded, coloring | The text, and a small spinner in the corner |
| Done | The page |
| Another asked meanwhile | This one's answer is dropped |

- Changing the selection sets the form back to `page`.
- A disk change asks again with the same ID, without a spinner.
