# Viewmaster

A native Mac viewer for a folder of Markdown files. Marked's rendering, with a sidebar.

Click through your notes the way you clicked through a View-Master reel: one folder per window,
the folder tree on the left, the rendered document in the middle, an Inspector on the right.
A viewer, except that task-list checkboxes can be checked off and saved.

Personal project, macOS 26 or later. See `docs/spec.md` for the product and `ARCHITECTURE.md`
for how it's built.

```bash
swift test
./scripts/build-app && open .build/Viewmaster.app
```
