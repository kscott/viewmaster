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
| The page fills its pane (75ch column removed, #15) | done | 001 US1 |
| Images as the note has them; broken-image icon | done | 001 US1 |
| iCloud files not yet downloaded | done | 001 US2, US3 |
| Updates through an in-app feed (Sparkle) | done | 002, #25 |
| Front matter hidden | done | 001 US1 |
| Light and dark, switching live | done | 001 US1 |
| View > Appearance: Match System, Light, Dark (Ken, 2026-12-01) | planned | 9 |
| Sidebar is the real folder | done | 001 US2, US3 |
| Clicking a folder opens it (chevron, README/index) | done | 001 US2 |
| Sidebar hide/show (⌃⌘S), resizable, remembered across launches | done | 001 US2, US4 |
| Live update keeping scroll position | done | 001 US3 |
| One folder per window; Finder, Dock, Open Recent, command line | done | 001 US4 |
| Default folder; empty window; quit on last close | done | 001 US4 |
| Never writes into the folder | done | FR-023, quickstart row 17 |
| The whole window held to the HIG; Viewmaster's own look | planned | 2 |
| Folder overview (subfolders, files with first lines and dates) | planned | 8 |
| Checkboxes work (toggle saves one item) | planned | 6, needs open question 1 |
| Hidden files on demand (⌘⇧., `.git` dimmed) | planned | 9 |
| Inspector (file info, counts, git status) | planned | 8 |
| Get Info in Finder (⌘I) | planned | 8 |
| Front matter viewable as a table | planned | 8, needs open question 7 |
| Open With menu and ⌘E | planned | 9 |
| A file given to Viewmaster, not a folder (Open dialog, `open -a`, Dock): open question 16; today says "was removed" (#31) | planned | 9 |
| CSV and TSV as tables | planned | 9 |
| Code files highlighted; minified JSON pretty-printed | planned | 9 |
| PDFs in the Mac's PDF viewer | planned | 9 |
| Quick Look for everything else | planned | 9, needs open question 2 |
| Embedded terminal (SwiftTerm), beside or below, flip command | planned | 7, needs open question 10 |
| Panels remember sizes and visibility | sidebar done; planned for the rest | 7 and 8, per panel |
| Native full screen and Split View, panels slide away | planned | 2 |
| App icon (View-Master reel) | done (#19) | 1 |

## Engineering requirements (constitution, `CLAUDE.md`)

| Requirement | Status | Where |
|---|---|---|
| Signed and notarized; other Macs get the installed app | done (#23, `scripts/release`) | 1 |
| Drag-to-Applications `.dmg` on a GitHub Release (Ken, 2026-12-01) | done (#23, `scripts/release`) | 1 |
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
| 1 Undo for checkboxes | 6 |
| 2 What "too much" Quick Look means | 9 |
| 3 One theme or switchable | settled 2026-12-02: switchable themes covering page and sidebar; default built in 001. Switching in 9 |
| 4 Search: filenames or full text | 4 |
| 5 Links between notes | 3 |
| 6 Outline / table of contents | 5 |
| 7 Where front matter shows | 8 |
| 8 `vm` command | dotfiles, not the app |
| 9 Hand-off to Marked | not yet placed |
| 10 Widescreen uses | 7 |
| 11 Named layouts | later, after 7 |
| 12 Pinned and Recent | not yet placed |
| 13 Viewmaster's own look | 2; moving the page off Marked's styles reopens principle I |
| 14 Double-click a folder to open its own window | not yet placed; Ken undecided |
| 15 Window tabs | 2 |
| 16 File > Open… | start folder settled 2026-12-05; accepting a Markdown file in 2 |
| 17 Sidebar in the default theme: icons, symlink badge, glass or page-colored | 2 |

## Order

Each step is a GitHub milestone, created when the step starts; its issues are filed then.

0. **First version** (milestone 1, issues #2–#5) — spec 001: rendering, sidebar, live
   updates, launch. Done with #5.
1. **Ship it** (milestone 2) — icon, notarized `.dmg`, Sparkle updates (spec 002), all done.
   Open: the page loses its theme when the app runs from another volume (#27).
2. **Look and feel** (Ken, 2026-12-05: "the overall UI is nowhere near where I want it") — a
   spec of its own. The whole window held to the HIG (`~/Notes/engineering/apple-hig/`) and
   checked against Finder, Mail and Notes: the default theme's page and sidebar (open
   questions 13 and 17), the empty window, Settings, the toolbar, spacing, materials and
   type, on all three of Ken's screens. Starts from `docs/hig-review.md` (2026-12-05), whose
   two bugs are fixed ahead of it and whose missing standard commands (Find, text size, Print,
   drag out of the sidebar) are features to plan here.
3. **Links between notes.**
4. **Search.**
5. **Outline / table of contents.**
6. **Checkboxes.**
7. **Terminal panel.**
8. **Inspector** — with Get Info, front matter view, folder overview.
9. **The rest** — other file kinds, Open With, hidden files, appearance control, switchable
   themes (open question 3).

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
