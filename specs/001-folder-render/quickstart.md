# Quickstart: validating 001 Folder + Render

## Gates

```bash
./scripts/lint        # zero warnings
./scripts/coverage    # all tests; ViewmasterCore ≥ 95%
./scripts/build-app   # also fails if the theme isn't inside the app
open .build/Viewmaster.app
```

## Fixture folder

Make one in `/tmp`: it's throwaway, and outside iCloud Drive. With Desktop & Documents syncing,
iCloud resets a `chmod 000` folder to `drwx------` within a second (found 2026-12-02), so the
unreadable folder wouldn't stay unreadable.

```bash
fx=/tmp/vm-fixture && mkdir -p "$fx/Projects/Deep/Deeper" "$fx/.hidden"
```

Put in it: a `README.md`; a note with headings, a table, a code fence, footnotes, a task list,
YAML front matter, a local image beside it, a missing image and an `https` image; a `.pdf` and a
`.csv`; a `Projects/Deep/Deeper/note.md`; a folder with no README; an unreadable folder
(`chmod 000`); a symlink to a parent folder.

## Live review (Ken)

| # | Do | Expect | Covers |
|---|---|---|---|
| 1 | Set no default folder; launch | Open dialog | FR-004a |
| 2 | Cancel it | Empty window: menus, empty sidebar, "No folder open" | FR-004a |
| 3 | File > Open… the fixture | Fills the same window; README shown | US2.3, clarifications |
| 4 | Click each note; compare with Marked | Same look; front matter hidden; text fills the pane | US1, SC-001 |
| 5 | Toggle dark mode | Page follows live | FR-012 |
| 6 | Images | Local shows; one that doesn't load is a broken-image icon whose hover gives its alt text and source | FR-020/021 |
| 7 | Click a web link, a footnote, a link to another note | Browser; jumps in page; nothing | FR-022 |
| 8 | Keyboard only: reach `Deeper/note.md` | Arrows work; right expands, left collapses | SC-008 |
| 9 | ⌃⌘S; drag the divider; relaunch | Hides/shows; width remembered | FR-009, FR-004 |
| 10 | Edit a note elsewhere, scrolled halfway | Re-renders under a second, same place | SC-004 |
| 11 | Add, rename, delete files from Finder | Sidebar follows; deleted selected file says it's gone | US3 |
| 12 | Select the PDF; the empty-README folder; the unreadable folder; the loop | "No preview available"; placeholder with counts; reasons named | FR-016/017/019 |
| 13 | `open -a Viewmaster ~/Notes /tmp/vm-fixture` | Two windows | FR-002 |
| 14 | Set the default to `~/Notes`; close all windows | App quits | FR-004b |
| 15 | Launch | `~/Notes` opens | FR-004a |
| 16 | Rename the default folder away; launch | Told it's missing, Settings opens | FR-004a |
| 17 | `git status` in the fixture and `~/Notes` | Nothing changed | SC-006 |
| 18 | `nettop` on Viewmaster's WebKit networking process while reading a note with a remote image | Connections only to the image's own host; nothing for the theme | R6 |
| 19 | Copy `.build/Viewmaster.app` to `/Applications`, move `.build` aside, launch, repeat 4 | Theme present: the app isn't leaning on the build folder | R4 |
