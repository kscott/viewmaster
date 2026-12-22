# HIG review: the folder window

2026-12-05, against the build at main `21d2068`. Each finding names the HIG page it comes
from; the pages are in `~/Notes/engineering/apple-hig/`. Checked live on the home ultrawide
(2560×1080) with `~/Notes` open: the window, every menu, Settings, Help and full screen.
Not checked: Dark Mode (it needs the system appearance switched) and the two laptops.

Two findings are bugs and get fixed on their own. The rest feed the Look and feel spec
(Look and feel milestone) or a feature already planned in GitHub.

## Bugs

**View > Show Sidebar never says Hide Sidebar.** The item toggles the sidebar, but its title
stays "Show Sidebar" both ways. *The menu bar*: "Ensure that each show/hide item title reflects
the current state." Cause: `SidebarCommands()` follows SwiftUI's own split view, and the window
uses `NSSplitViewController`. AppKit's standard Toggle Sidebar item retitles itself from the
split view controller.

**Help > Viewmaster Help opens "Help isn't available for Viewmaster."** *The menu bar*: the Help
menu gives access to the app's help. There is none. Take the item out; macOS still puts its
search field in the Help menu. The alert also shows a blank placeholder icon, since the app has
no icon yet (Ship it covers that).

## Already right

- Menu bar order, the app menu, File (Open…, Open Recent with Clear Menu, Close; Close All on
  Option), and the Window menu (Minimize, Zoom, Bring All to Front, the window list).
- Settings: in the app menu at ⌘,; titled "Viewmaster Settings"; Minimize and Zoom dimmed
  (*Settings*).
- Window title is the folder name: short, never the app name (*Toolbars*).
- Sidebar toggle at the toolbar's leading edge, also in the View menu and on ⌃⌘S (*Toolbars*,
  *Split views*).
- Split view: thin divider, minimum widths that keep it visible (*Split views*).
- Relaunch restores windows, sizes, places, selection and expanded folders (*Launching*,
  *Outline views*: "Retain people's expansion choices"). Six quit-and-relaunch cycles left the
  window exactly where it was.
- Long names truncate in the middle (*Outline views*).
- Full screen is the system's own, on 🌐F and View > Enter Full Screen (*Going full screen*).

## For the Look and feel spec

Settled in spec 003 (#75), 2026-12-21, unless a finding's last line says otherwise.

**Full screen wastes the screen.** On the ultrawide the page stayed 75 characters wide and sat
alone in a field of white. That width was Claude's suggestion, never Ken's (spec history,
2026-11-29); the page now fills its pane, as Marked's does (issue #15). How the extra width is
used is #47 (widescreen), and the document in its own panel of a size Ken sets
(#39) is one answer. *Going full screen*: "adjust the proportions of your
interface without changing which items appear."
**Open:** not part of spec 003; #47 and #39.

**The sidebar and toolbar stay put in full screen.** The spec says they slide away and come back
at the edge. *Going full screen*: "Prioritize content by temporarily hiding toolbars and
navigation controls." Ken's leaning toward fixed panels (#39) would keep them
put; that question decides this one.
**Open:** not part of spec 003; #34 and #39.

**Sidebar rows aren't system rows.** They are taller than Finder's and ignore System Settings >
Appearance > Sidebar icon size. *Sidebars* (macOS): row height, text and glyph size follow
that setting. A native outline view gets this without extra work (already in the backlog:
`NSOutlineView`).
**Settled:** the sidebar is an `NSOutlineView` and follows the setting (FR-001).

**Sidebar icons are gray.** *Sidebars*: "By default, sidebar icons use your app's accent
color", and people who change the system accent color expect sidebar icons to follow it.
Finder's are accent-colored. Part of #38 and #33. The link badge's colors (#28: gray disc
in Dark Mode, bright on a selected row) were set against gray icons; revisit them when the
icons take color (Ken, 2026-12-05).
**Settled:** system symbols in the accent color, the badge revisited (FR-002, FR-006).

**Nothing is highlighted while the top folder shows.** The opened folder has no row, so when
its overview is on the page the sidebar has no selection. *Split views*: "persistently
highlight the current selection in each pane that leads to the detail view."
**Settled:** the folder's name heads the tree and is clickable; as in Mail, it's never highlighted
(FR-003).

**The title doesn't follow the selection.** With `doing.md` on the page the window still says
"Notes". *Toolbars*: a title "helps people confirm their location" and tells windows apart.
The file as title with the folder as subtitle is the Mail and Xcode pattern.
**Settled:** the title is the path to what's showing (FR-007).

**A hairline under the title bar.** To check against Finder and Notes side by side. *Toolbars*:
"Reduce the use of toolbar backgrounds"; use a scroll edge effect to set the toolbar apart
from content.
**Settled:** the bar takes the page's color and text blurs as it scrolls under. The thin line left
is the system's own, kept (FR-008).

**Settings is one centered row.** Current Mac settings windows use a form: labels leading,
controls trailing, grouped. It holds one setting today, so this is small.
**Settled:** a grouped form, its folder chooser a sheet (FR-010, FR-016).

**File extensions always show.** *File management*: hide extensions by default, but follow the
person's choice. The Finder setting "Show all filename extensions" is that choice. Kept as is:
Ken, 2026-12-05, "always show them. that is my starting point" (spec 003, FR-005).

**The sidebar doesn't collapse when the window gets narrow.** *Sidebars* (macOS): consider
hiding it automatically, as Mail does. Ken leans the other way: panels keep their size until he
changes them (#39).
**Open:** not part of spec 003; #39.

**Scroll position isn't restored on relaunch.** *Launching*: "scroll the view to people's most
recent position."
**Settled:** restored (FR-011).

## Missing standard commands

Each is a feature, so each goes through Spec Kit, planned in the Look and feel milestone.

- **Find in the page** (⌘F, ⌘G): *The menu bar*, Edit > Find.
- **Text size** (⌘+, ⌘−, ⌘0): the View menu items every reading app has (Safari, Mail,
  Marked).
- **Print** (⌘P): *The menu bar*, File > Print….
- **Drag an item out of the sidebar** to Finder or an editor: *Drag and drop* (macOS).
- **Window tabs** (Show Tab Bar, Show All Tabs) come free from macOS and are untested: #36.
