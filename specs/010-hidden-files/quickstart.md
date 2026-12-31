# Checking hidden files

Build with `./scripts/build-app`, then open the Viewmaster project in it.

1. **Show them:** press ⌘⇧. The hidden folders appear above the others and the hidden files among the files. The
   sidebar doesn't flash or jump.
1. **Read one:** open `.claude`, then a file in it. It looks and works like any other.
1. **Hide them:** press ⌘⇧. again. The page stays where it is and nothing is selected.
1. **Show them again:** `.claude` is still open and the file is selected.
1. **`.git`:** it's dimmed, with no chevron. Click it: nothing happens. Go past it with the arrow keys: they skip it.
1. **A page of counts:** click `Sources`, then press ⌘⇧. The counts match the sidebar both ways.
1. **View menu:** the item says Show Hidden Files or Hide Hidden Files, whichever it will do.
1. **Two windows:** showing them in one doesn't change the other.
1. **Quit and reopen:** each window is as it was, with the hidden file still showing.
1. **The Open dialog:** press ⌘O, then ⌘⇧. The dialog shows hidden items and the window behind it doesn't change.
   `.git` is dimmed, and so is everything in it.
1. **A link into `.git`:** in a test note, click a link to `.git/config`. The status bar says Viewmaster doesn't show
   what's inside.
1. **Handed in:** `open -a .build/Viewmaster.app .git/config`. The project's window says the same on the page.
1. **Light and dark:** the dimmed row reads as dimmed in both.
