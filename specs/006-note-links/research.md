# Research: links between notes (spec 006, #40)

## The trial, 2026-12-25

A throwaway build (never merged) that clicked links itself, measured the toolbar, and put pages back at
places recorded at other text sizes.

| Question | Result |
|---|---|
| What the app is told for each kind of link | Every link reaches the app with its full address: relative, absolute, up a folder, with a heading, with spaces, accents or `%` in the name, and `tel:` or another app's. One exception, next. |
| A literal `file:///` link | WebKit drops it. The app never hears of the click. |
| `[x](#)`, `[x]()` and `[x](./)` | All arrive as the note's folder; the first with an empty `#`. |
| A `?` in a file's name | Written as `%3F` it arrives whole. Written plainly, everything after it is taken as a query. |
| Asking the page for its place just before leaving | Always answered, with the right place and from the right page, even straight after scrolling. |
| A place recorded at 50% to 200%, shown again at normal size | Same paragraph in all 7 tries. Using the recorded offset as it stands landed elsewhere in all 7. |
| Which files would run | The Mac's own file types tell: everything that's an "executable" or a "script" covers apps, `.command`, `.tool`, `.sh`, `.py`, `.js`, AppleScripts, `.jar` and programs with no extension. PDFs, text, JSON, Swift source, archives and `.rtfd` aren't. |
| Room for the arrows, the title and the find bar | They fit from a page column of 560 points beside the narrowest sidebar, a window of about 741; and in a window of 700 with the sidebar hidden. Measured in steps of 20. |
| Whether a shorter title frees room | No. The narrowest width is the same for a short name, a long one and a path. |

The first try at putting a place back missed once: the page was still holding an earlier spot. It has to
let go of that first.

## Decisions

- **Pages carry the file they came from.** Without it a link to the note already showing can't be told from
  one to another note.
- **Anything the page tries to load, other than the app's own page, is treated as a link.** That covers
  right-click > Open Link, which wasn't tried.
- **`file:///` links are passed on by the page's script,** since WebKit won't.
- **The page is asked for its place as he leaves it,** instead of trusting the last report, which comes 250 ms
  after scrolling stops.
- **A place is kept with the text size it was read at.** Going back sets that size, scrolls, then goes to
  normal size holding the text at the top, before the page is shown.
- **A linked note is shown straight from disk,** without waiting for the sidebar to read the folders above it.
- **Would it run? The Mac's file type decides,** after following a symlink. Not the "executable" permission,
  which ordinary text files can have.
- **The narrowest page column becomes 560 points and the narrowest window 750.**
- **The status bar is part of the window's body, below the page.** Apple's guide for path controls: "use a
  path control in the window body, not the window frame". It's AppKit's own path control, as in Finder.
- **The arrows are AppKit's own navigation item,** placed before the title by the toolbar, with the same high
  priority as the find bar so neither goes to the overflow menu.

## Alternatives not taken

- **WebKit's own back list.** Every page loads from one address, so it can't tell them apart.
- **The trail in the window's stored state.** It would come back after a relaunch and be written on every step.
- **Safari's status bar as it is,** over the page only while pointing. Ken chose Finder's permanent bar.

## Settled in the build

- **Terminal settings files and shortcut files** (`.terminal`, `.fileloc`, `.inetloc`) can hold a command or lead
  to an app, and their type doesn't say so. They're named one by one and shown in Finder too. A Finder alias
  is judged by what it leads to.
- **The path has names alone.** Ken, seeing the icons: "those looked terrible they were skewed and didn't fit".
- **Something gone that Back leads to** is said and dropped from the trail, so the next press gets past it.
