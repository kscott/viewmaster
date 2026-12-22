# Quickstart: checking Look and feel, the basics

## 1. Gates

```bash
./scripts/lint        # zero warnings
./scripts/coverage    # all tests; Core at the gate
```

## 2. Build and set up

```bash
./scripts/build-app && open .build/Viewmaster.app
```

Review folder in `/tmp` (never `~/` or the Desktop):

```bash
mkdir -p /tmp/vm-review/engineering/apple-hig && cd /tmp/vm-review
printf '# To do\n' > todo.md; printf 'a,b\n1,2\n' > movies.csv; printf '{}\n' > settings.json
printf 'x\n' > notes.txt; printf 'x\n' > design.sketch
for i in $(seq 1 200); do echo "Line $i"; echo; done > engineering/apple-hig/sidebars.md
ln -s ../todo.md engineering/todo-link.md
```

Claude walks each step below first and fixes anything that doesn't work before handing it to Ken.

## 3. Live review (Ken), light and dark, on each of the three screens

| # | Do | Expect |
|---|---|---|
| 1 | Open `/tmp/vm-review` beside Mail | Rows, text and icons the size of Mail's; `vm-review` as the heading, dim gray bold, at the chevrons' left edge, the tree under it; icons shrink at the same depth as Mail's |
| 2 | System Settings > Appearance > Sidebar icon size: Small, Medium, Large | The sidebar follows each, no relaunch (SC-001) |
| 3 | Change the accent color; then Multicolor | Icons follow at once; under Multicolor, Viewmaster's own color (SC-002) |
| 4 | Look at each file | Its kind's symbol; `design.sketch` a plain page; every name with its extension |
| 5 | Click the leading chevron on `engineering` | It opens or closes; the page doesn't change |
| 6 | Click the name `engineering` | Its page shows and it opens |
| 7 | Select `sidebars.md` | Title `vm-review › engineering › apple-hig › sidebars.md` |
| 8 | Narrow the window | The title shortens at the end, as AppKit does it |
| 9 | Click the `vm-review` heading; press ↓, then ↑ | Folder's page, title `vm-review`, nothing highlighted; ↓ selects the first item, ↑ goes back to the folder's page |
| 10 | The link badge on `todo-link.md` | Clear on the colored icon, selected or not |
| 11 | Compare the top edge with Finder, Mail and Notes | Same line where toolbar meets content |
| 12 | The sidebar's glass beside Finder's | The same system glass (#78 for page-colored glass) |
| 13 | Scroll `sidebars.md` halfway, ⌘Q, relaunch | Back at the same place (SC-004) |
| 14 | File > Open… two more folders | Each new window offset from the last |
| 15 | Settings (⌘,), Choose… | Grouped form; the chooser is a sheet on Settings, the folder windows still work |

Ken's OK on all fifteen closes #75 (SC-005).
