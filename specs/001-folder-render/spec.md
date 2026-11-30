# Feature Specification: Folder + Render

**Feature Branch**: `001-folder-render`

**Created**: 2026-11-29

**Status**: Draft

**Input**: User description: "Folder + render: open a folder, browse it in the sidebar, and read the selected Markdown file rendered as Marked renders it"

## Clarifications

### Session 2026-11-29

- Q: When a note's relative link to another file in the folder is clicked, what happens in this feature? → A: Nothing. Following links is a later feature; it will likely select the linked item in the sidebar, or open it in its default app depending on what the item is.
- Q: When a folder window first opens with nothing selected, what does the main pane show? → A: The top folder as if selected: its `README.md` or `index.md` rendered, or the folder placeholder.
- Q: What happens when Viewmaster launches with no folder windows to bring back? → A: It opens the default folder chosen in Settings, unless something else says where to start (a folder passed in from Finder, the Dock or the command line, or windows restored from last time). With no default set, the Open dialog appears; cancelling it leaves an empty window (menus, an empty sidebar, and a main pane saying no folder is open). A folder opened from the empty window fills it. If the default folder is missing, Ken is told, naming it, and Settings opens.
- Q: What happens when the last window closes? → A: The app quits.
- Q: How do files that aren't Markdown appear until their previews are built? → A: Listed normally. Selecting one shows the file's name and "No preview available". Other views (file info, git status) still fill in for it once those features exist.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Read a Markdown file from a folder (Priority: P1)

Ken opens a folder (usually `~/Notes`). The window shows the folder's contents in a sidebar on the left. He clicks a Markdown file and reads it on the right, rendered the way Marked renders it.

**Why this priority**: This is the app. Everything else in `docs/spec.md` builds on a window that holds a folder and shows a rendered file.

**Independent Test**: Open a folder holding a few Markdown files, click one, and compare the page with the same file open in Marked. Same structure, same styling.

**Acceptance Scenarios**:

1. **Given** the app is running, **When** Ken chooses File > Open… and picks a folder, **Then** a window opens with that folder's name in the title and its contents in the sidebar, and the main pane shows the top folder as if it were selected (its README or index, or the folder placeholder).
2. **Given** a folder window, **When** Ken clicks a Markdown file, **Then** the main pane shows it rendered with the bundled theme.
3. **Given** a rendered file with headings, lists, tables, code blocks, footnotes and task-list items, **When** it's shown beside the same file in Marked, **Then** the two match in structure and styling.
4. **Given** a file with YAML front matter, **When** it's rendered, **Then** the front matter doesn't appear in the page.
5. **Given** a wide window, **When** a file is rendered, **Then** the text column stays near 75 characters wide and doesn't stretch with the window.
6. **Given** the Mac is in dark mode, **When** a file is rendered, **Then** the page uses the theme's dark appearance, and switches when the system appearance changes.

---

### User Story 2 - Browse the folder tree (Priority: P1)

The sidebar is the real folder: subfolders and real filenames, in an outline that opens a folder when it's clicked. Ken moves through it with the mouse or the keyboard.

**Why this priority**: Browsing is the reason the app exists rather than just using Marked. Without it, story 1 is Marked with extra steps.

**Independent Test**: Open a folder with nested subfolders and mixed file types. Expand, collapse and select with both mouse and keyboard; check every item matches what Finder shows.

**Acceptance Scenarios**:

1. **Given** a folder window, **When** the sidebar is shown, **Then** it lists the folder's subfolders, then its files, each group sorted by name the way Finder sorts (case-insensitive, numbers in numeric order).
2. **Given** a collapsed subfolder, **When** Ken clicks it, **Then** it's selected and expands in place; clicking it again collapses it. A small chevron marks it as something that opens; there are no disclosure triangles.
3. **Given** a selected folder, **When** it contains `README.md` or `index.md`, **Then** the main pane shows that file rendered (README first if both exist).
4. **Given** a selected folder with neither, **When** it's selected, **Then** the main pane shows a placeholder with the folder's name and how many subfolders and files it holds. The full folder overview from `docs/spec.md` is its own feature.
5. **Given** the sidebar has focus, **When** Ken uses the arrow keys, **Then** up and down move the selection, right expands a folder, left collapses it or moves to its parent, and the main pane follows the selection.
6. **Given** a folder window, **When** Ken presses ⌃⌘S or the toolbar's sidebar button, **Then** the sidebar hides and the document takes the window; the same command brings it back.
7. **Given** the sidebar, **When** Ken drags its divider, **Then** it resizes, and the width and hidden or shown state are remembered across launches in the app's own settings.

---

### User Story 3 - Preview follows edits made elsewhere (Priority: P2)

Ken edits a note in another app (or Claude edits it). When the file is saved, the page re-renders in place without losing his place. Files and folders added or removed on disk show up in the sidebar without a relaunch.

**Why this priority**: Step 4 of the product's core workflow. The app is usable without it for reading, but not as the reading window beside an editor, which is how Ken will use it.

**Independent Test**: With a file open and scrolled halfway down, change it from another app and save. Then create, rename and delete files in the folder from Finder or a shell.

**Acceptance Scenarios**:

1. **Given** a rendered file scrolled partway down, **When** the file changes on disk, **Then** the page re-renders within a second and keeps the scroll position.
2. **Given** a folder window, **When** a file or subfolder is added, renamed or removed on disk, **Then** the sidebar shows the change within a second, keeping the current selection and expanded folders.
3. **Given** the selected file is deleted or moved away on disk, **When** that happens, **Then** the main pane says the file is gone, naming it, rather than showing the old render.

---

### User Story 4 - Open folders the Mac ways (Priority: P2)

Besides File > Open…, a folder opens from Finder, from a drop on the Dock icon, from Open Recent, and from the command line. Each folder gets its own window, and the windows come back after a relaunch.

**Why this priority**: The open dialog alone makes the app usable. These make it feel like a Mac app (constitution IV) and fit how Ken already works in the terminal.

**Independent Test**: Open folders each of these ways, including two at once from the command line; quit and relaunch.

**Acceptance Scenarios**:

1. **Given** the app, **When** Ken runs `open -a Viewmaster ~/Notes ~/dev/penventory/docs`, **Then** each folder opens in its own window.
2. **Given** a folder, **When** it's dropped on the Dock icon or opened from Finder with Viewmaster, **Then** it opens in a new window.
3. **Given** folders opened before, **When** Ken opens File > Open Recent, **Then** they're listed and each one reopens.
4. **Given** open folder windows, **When** the app quits and relaunches, **Then** the same windows reopen with their folder, selection and sidebar state.
5. **Given** a default folder set in Settings and no windows to restore, **When** the app launches with no folder handed to it, **Then** the default folder opens in a window.
6. **Given** no default folder set, **When** the app launches with nothing to restore or open, **Then** the Open dialog appears.
7. **Given** that launch Open dialog, **When** Ken cancels it, **Then** an empty window appears: the full menus, an empty sidebar, and a main pane saying no folder is open. File > Open… and Open Recent work from it.
8. **Given** a default folder that no longer exists, **When** the app would open it, **Then** it tells Ken the folder is missing, naming it, and then opens Settings.
9. **Given** an empty window, **When** Ken opens a folder from it, **Then** the folder opens in that window rather than a new one.

---

### Edge Cases

- **A file that isn't Markdown** (PDF, CSV, image, code, anything else) is listed normally in the sidebar, since the sidebar is the real folder. Selecting it shows the file's name and "No preview available". Those previews are later features; other views, such as the Inspector's file info and git status, still fill in for the file once they exist.
- **Hidden items**: files and folders whose names start with `.` (including `.git`) aren't listed, matching Finder's default. Showing them on demand is a later feature (`docs/spec.md`, "Hidden files on demand").
- **An unreadable file** (permissions, not valid text) shows a message in the main pane with the file's name and what went wrong. Never a blank pane.
- **An unreadable subfolder** is listed but shows, when opened, that its contents can't be read and why.
- **The opened folder itself disappears** (deleted, renamed, unmounted): the window says so, naming the folder.
- **An empty folder** shows an empty sidebar with a note that the folder is empty.
- **A remote image** (`http`/`https` URL) doesn't load; a broken-image icon takes its place, and hovering shows what it was: its alt text and URL (constitution VI).
- **A local image** referenced by a relative path loads from beside the file.
- **A missing local image** gets the same broken-image icon; the hover shows its alt text and path.
- **Links**: a web link opens in the default browser. A link to another note or file isn't followed inside the app in this feature (spec open question 5); clicking it does nothing.
- **Task-list checkboxes** render as Marked renders them but can't be toggled yet; toggling is a later feature.
- **A very large Markdown file** (several MB) still renders; the window stays responsive while it does.
- **A symlinked file or folder** inside the opened folder is listed and opens like the real thing.
- **The same folder in two windows** works, though it isn't designed for.

## Requirements *(mandatory)*

### Functional Requirements

**Opening folders**

- **FR-001**: Users MUST be able to open a folder with File > Open…, and the app MUST open each folder in its own window, titled with the folder's name.
- **FR-002**: The app MUST open folders handed to it by Finder, a drop on the Dock icon, and the command line (`open -a Viewmaster <folder>…`), one window per folder.
- **FR-003**: The app MUST list recently opened folders under File > Open Recent.
- **FR-004**: The app MUST reopen its folder windows after a relaunch, with each window's folder, selection, and sidebar width and visibility.
- **FR-004a**: Settings (⌘,) MUST let Ken choose a default folder, stored in the app's own settings. At launch, with no windows to restore and no folder handed to the app, the default folder MUST open. With no default set, the Open dialog MUST appear; cancelling it MUST leave an empty window with the full menus, an empty sidebar and a main pane saying no folder is open. A default folder that no longer exists MUST be reported by name, then Settings MUST open. A folder opened from an empty window MUST open in that window.
- **FR-004b**: Closing the last window MUST quit the app.

**Sidebar**

- **FR-005**: The sidebar MUST list the opened folder's subfolders and files as they are on disk, with their real names, subfolders first, each group in Finder's name order.
- **FR-006**: The sidebar MUST NOT list items whose names start with `.`.
- **FR-007**: Clicking a folder MUST select it and expand it in place; clicking a selected, expanded folder MUST collapse it. Folders MUST show a chevron hint and no disclosure triangles.
- **FR-008**: The sidebar MUST support keyboard navigation: up/down to move, right to expand, left to collapse or go to the parent.
- **FR-009**: ⌃⌘S and a toolbar button MUST hide and show the sidebar. The sidebar MUST be resizable by dragging its divider.
- **FR-010**: The sidebar MUST reflect files and folders added, renamed or removed on disk within one second, keeping selection and expansion where those items still exist.

**Main pane**

- **FR-011**: Selecting a Markdown file MUST render it with the same engine and options Marked uses, styled by a theme bundled with the app whose CSS is copied from Marked's GitHub theme.
- **FR-012**: The theme MUST provide light and dark appearances and follow the system appearance, switching live.
- **FR-013**: The rendered text column MUST stay near 75 characters wide regardless of window width.
- **FR-014**: YAML front matter MUST NOT appear in the rendered page.
- **FR-015**: Code blocks MUST be syntax-highlighted with a highlighter bundled with the app.
- **FR-016**: Selecting a folder MUST show its `README.md`, or else its `index.md`, rendered. A folder with neither MUST show a placeholder naming the folder and counting its subfolders and files. A newly opened window with nothing selected MUST show the top folder this way.
- **FR-017**: Selecting a file that isn't Markdown MUST show the file's name and "No preview available". The selection MUST otherwise behave like any other, so later views (Inspector, git status) fill in for it.
- **FR-018**: When the displayed file changes on disk, the page MUST re-render within one second and keep its scroll position.
- **FR-019**: When a file, subfolder or the opened folder can't be read, or disappears, the window MUST say so, naming the item and what went wrong. The app MUST NOT show a blank pane or a stale render in its place.

**Local only and read only**

- **FR-020**: The app MUST make no network requests. Remote images MUST NOT load. Any image that doesn't load, remote or missing, MUST show a broken-image icon in its place, with a hover that shows its alt text and source.
- **FR-021**: Local images referenced by relative path MUST load from the file's folder.
- **FR-022**: Web links MUST open in the default browser rather than inside the app.
- **FR-023**: The app MUST NOT write anything into the opened folder: no settings, caches, indexes or lock files. All remembered state lives in the app's own storage.

### Key Entities

- **Folder window**: one opened folder. Holds which folder it is, the selected item, which subfolders are expanded, and the sidebar's width and visibility.
- **Empty window**: a window with no folder: full menus, an empty sidebar, and a main pane saying no folder is open. Opening a folder from it fills it.
- **Folder tree**: the folder's contents as the sidebar shows them: subfolders and files, their names, order and nesting, and which items can't be read.
- **Selection**: the one item shown in the main pane: a Markdown file, a folder (shown through its README or index, or the placeholder), or another kind of file.
- **Rendered page**: what the main pane shows for a Markdown file: the file's content as Marked would render it, without front matter, in the bundled theme, plus notes for remote or missing images.
- **Pane message**: what the main pane shows instead of a page: an unreadable item, a missing item, an empty folder, "No preview available". Always names the item.
- **Recent folders**: folders opened before, most recent first, kept in the app's own storage.
- **Default folder**: the folder chosen in Settings to open at launch when nothing else says where to start. May be unset.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Side by side with Marked, every note in a sample of 20 real notes from `~/Notes` (chosen to cover headings, lists, tables, code, footnotes, task lists, front matter and images) renders with no difference Ken considers wrong.
- **SC-002**: Opening `~/Notes` (a few hundred files) shows the sidebar in under one second.
- **SC-003**: Selecting a typical note (under 50 KB) shows the rendered page in under half a second.
- **SC-004**: A save in another app shows in the page within one second, at the same scroll position.
- **SC-005**: Every error case in Edge Cases produces a message naming the item; none produces a blank pane.
- **SC-006**: After using the app on a folder that's a git repo, `git status` in that folder shows nothing the app created or changed.
- **SC-007**: With network monitoring on, opening and reading notes, including ones with remote images, makes zero network requests from the app.
- **SC-008**: Ken can open a folder, find a note three levels deep and read it using only the keyboard.

## Assumptions

- **Single user.** Ken, on his own Macs, macOS 26 or later.
- **Markdown files** are the extensions Core already recognizes: `md`, `markdown`, `mdown`, `mkd`, `mmd`.
- **Out of scope for this feature**, each its own feature later: checkbox toggling, the folder overview, showing hidden files, CSV/TSV tables, code-file highlighting, PDF viewing, Quick Look for other files, the Inspector, the terminal panel, front matter viewing, Open With and ⌘E, Get Info, following links between notes, search, outline/TOC, full-screen polish beyond standard behavior, and theme switching.
- **Links between notes** aren't followed yet; clicking one does nothing in this feature. Web links open in the default browser, which is the browser making the request, not the app.
- **Marked's render options** are matched as closely as they can be found; the existing backlog item ("Match Marked's Apex options") is part of meeting SC-001.
- **One theme** in this feature. Whether themes become switchable is spec open question 3 and stays open.
- **Symlinks** are followed. A symlink loop is shown as unreadable rather than followed forever.
- **Opening a single file** (rather than a folder) isn't part of this feature.
- **Sorting** follows Finder's name order; no other sort orders in this feature.
