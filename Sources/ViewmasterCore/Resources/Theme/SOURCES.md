# Theme sources

Vendored web files (constitution 1.0.1, Technical Constraints: Dependencies). Copied unchanged
on 2026-11-29 from Marked 3.2.38 (`/Applications/Marked.app/Contents/Resources/`) on primo, unless the row
says otherwise.

| File | Source | Version | License |
|---|---|---|---|
| `github.css` | `github.css` | Marked 3.2.38 ("GitHub" by Brett Terpstra) | Marked's; header notice kept as it asks. Private, personal use (`docs/spec.md`). |
| `syntax-github.css` | `syntax/github.css` | Highlight.js theme "GitHub" (2021-05-15) | BSD-3-Clause, with Highlight.js |
| `syntax-github-dark.css` | `syntax/github-dark.css` | Highlight.js theme "GitHub Dark" | BSD-3-Clause, with Highlight.js |
| `highlight.min.js` | npm `@highlightjs/cdn-assets` 11.13.0 (2027-01-02, #166): its `highlight.min.js`, then each of its `languages/*.min.js` that isn't already in that | Highlight.js 11.13.0 (git 8c9ed72808) | BSD-3-Clause, `LICENSE-highlight.js.txt` |
| `viewmaster.css`, `find.css`, `tint.css`, `page.js`, `viewmaster.js`, `find.js`, `color-worker.js` | Viewmaster's own | — | — |

To update one, copy the new file over the old, change its row here, and note it in
ARCHITECTURE.md's decision log.
