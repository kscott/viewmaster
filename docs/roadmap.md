# Viewmaster — Roadmap

Every requirement Viewmaster has, from `docs/spec.md`, the constitution and `CLAUDE.md`, with
where each one is planned. Nothing is dropped by leaving it off: an item that isn't planned
says so. Updated whenever work is planned, finished or changed.

Started 2026-12-01. Status: **done**, **in 001** (spec 001 has tasks for it), **planned**
(placed in the order below, not yet specified), **unplanned** (no place yet; needs Ken).

## Product requirements (`docs/spec.md`)

| Requirement | Status | Where |
|---|---|---|
| Rendering matches Marked | done, review open | 001 US1, T026 |
| Theme ships with the app | done | 001 setup |
| Readable line length (~75ch) | done | 001 US1 |
| Images as the note has them; broken-image icon | done | 001 US1 |
| iCloud files not yet downloaded | in 001 | US2, US3 |
| Updates through an in-app feed (Sparkle) | planned | 1 |
| Front matter hidden | done | 001 US1 |
| Light and dark, switching live | done | 001 US1 |
| View > Appearance: Match System, Light, Dark (Ken, 2026-12-01) | planned | after 001; place in order with Ken |
| Sidebar is the real folder | done; changes on disk in US3 | 001 US2 |
| Clicking a folder opens it (chevron, README/index) | done | 001 US2 |
| Sidebar hide/show (⌃⌘S), resizable | done; remembered across launches in US4 | 001 US2 |
| Live update keeping scroll position | in 001 | US3 |
| One folder per window; Finder, Dock, Open Recent, command line | in 001 | US4 |
| Default folder; empty window; quit on last close | in 001 | US4 |
| Never writes into the folder | in 001 | FR-023, quickstart row 17 |
| Folder overview (subfolders, files with first lines and dates) | planned | 2 |
| Checkboxes work (toggle saves one item) | planned | 3, needs open question 1 |
| Hidden files on demand (⌘⇧., `.git` dimmed) | planned | 4 |
| Inspector (file info, counts, git status) | planned | 5 |
| Get Info in Finder (⌘I) | planned | 5 |
| Front matter viewable as a table | planned | 5, needs open question 7 |
| Open With menu and ⌘E | planned | 6 |
| CSV and TSV as tables | planned | 7 |
| Code files highlighted; minified JSON pretty-printed | planned | 7 |
| PDFs in the Mac's PDF viewer | planned | 7 |
| Quick Look for everything else | planned | 7, needs open question 2 |
| Embedded terminal (SwiftTerm), beside or below, flip command | planned | 8, needs open question 10 |
| Panels remember sizes and visibility | planned | 5 and 8, per panel |
| Native full screen and Split View, panels slide away | unplanned | standard behavior only so far |
| App icon (View-Master reel) | planned | 1 |

## Engineering requirements (constitution, `CLAUDE.md`)

| Requirement | Status | Where |
|---|---|---|
| Signed and notarized; other Macs get the installed app | planned | 1 |
| Drag-to-Applications `.dmg` on a GitHub Release (Ken, 2026-12-01) | planned | 1 |
| CI on every branch, not only `main` and pull requests | unplanned | process gap below |
| Coverage gate rises when it can (Core is at 98.9%, gate 95%) | unplanned | process gap below |
| `/speckit-analyze` before implementing a feature | missed for 001 | process gap below |
| `/critique` once features land | planned | after 001 merges |
| Moving the Airbnb pin | backlog | `ARCHITECTURE.md` |
| Spec Kit upgrade procedure | as needed | `CLAUDE.md` |

## Open questions that block planned work

From `docs/spec.md`; each is settled with Ken before its feature's plan.

| Question | Blocks |
|---|---|
| 1 Undo for checkboxes | 3 |
| 2 What "too much" Quick Look means | 7 |
| 3 One theme or switchable | settled 2026-12-02: switchable themes covering page and sidebar; default built in 001. Switching not yet placed |
| 4 Search: filenames or full text | not yet placed |
| 5 Links between notes | not yet placed |
| 6 Outline / table of contents | 5 if an Inspector tab |
| 7 Where front matter shows | 5 |
| 8 `vm` command | dotfiles, not the app |
| 9 Hand-off to Marked | not yet placed |
| 10 Widescreen uses | 8 |
| 11 Named layouts | later, after 8 |
| 12 Pinned and Recent | not yet placed |
| 13 Viewmaster's own look | through themes; default theme now; moving the page off Marked's styles reopens principle I |
| 14 Double-click a folder to open its own window | not yet placed; Ken undecided |
| 17 Sidebar in the default theme: icons, symlink badge, glass or page-colored | default theme, 001 live review or after; Ken undecided |

## Order

Each step is a GitHub milestone, created when the step starts; its issues are filed then.

0. **First version** (milestone 1, issues #2–#5) — spec 001: rendering, sidebar, live
   updates, launch.
1. **Ship it** (milestone 2) — icon, notarized `.dmg`, Sparkle updates.
2. **Links between notes.**
3. **Search.**
4. **Outline / table of contents.**
5. **Checkboxes.**
6. **Terminal panel.**
7. **Inspector** — with Get Info, front matter view, folder overview.
8. **The rest** — other file kinds, Open With, hidden files, appearance control.

Everything else listed above matters (Ken, 2026-12-01) and gets a place as these land.

## Process gaps found 2026-12-01

- **Requirements outside a feature went untracked.** Distribution, CI and the icon had no plan
  because nothing listed every requirement; "Spec Kit is for features" was treated as "not
  planned". This document is the fix. Spec Kit's scope stays as the constitution has it.
- **No GitHub issues.** `CLAUDE.md`'s workflow is one issue per branch; there are none.
- **CI never ran on spec 001's branch.** No pull request, so only the local pre-push hook
  checked it.
- **Coverage gate not raised.** Core has been at 98.9% against a 95% gate.
- **`/speckit-analyze` skipped for 001.** The constitution names it as the cross-check.
