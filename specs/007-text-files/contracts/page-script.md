# Contract: the page's scripts

Core marks the page up, and the scripts act on the marks. They decide nothing about files.

## Markup from Core

| Markup | Meaning |
|---|---|
| `<pre class="viewmaster-source" lang="swift"><code>` | A whole file as source: no box, 14 points beside the notes' 16 |
| `viewmaster-wraps` on the same element | Long lines wrap |
| `data-color-now` | Longest text, in characters, colored as the page loads |
| `data-color-time`, `data-piece-time` | How long coloring may take in all, and what each colored piece costs |
| `<table class="viewmaster-table">` | A whole file as a table, styled as a note's |
| `<img class="viewmaster-picture">` | An SVG, no bigger than the window |
| `<p class="viewmaster-page-note">` | Why the page isn't what he'd expect |

Code blocks in notes keep `<pre lang>` and today's coloring.

## `viewmaster.js`

- Colors a short source file before the page first shows.
- Starts `color-worker.js` for a longer one, and stops it when its time is up or the text changes.
- Putting colors in keeps his place, and tells `find.js` the text nodes changed, so matches are found again.
- On a live update, the old colors stay until the new ones are ready.
- Posts `viewmasterColoring` with whether it's busy.

## `find.js`

- `reveal` also scrolls the page itself sideways when a match is off to the side.

## `color-worker.js`

- Gets the text and language; answers with the highlighted HTML and how many pieces it has. It loads only the bundled
  highlighter.
