# Implementation Plan: Zoom buttons in the toolbar

**Branch**: `issue-120` | **Date**: 2026-12-27 | **Spec**: [spec.md](spec.md)

**Input**: [spec.md](spec.md), the survey in [survey.md](survey.md), and the trial in [research.md](research.md).

## Summary

A Zoom Out and Zoom In control at the right end of the toolbar, built like the Back and Forward arrows. It asks its
window's model what each button is called, whether it's dimmed and what it does, which are the answers the View menu
already uses. It steps aside while the find bar is open.

**Waiting for Ken:** stepping aside replaces the » menu settled in the spec, because the trial showed » pushing the find
bar out of a narrow window. FR-006 and the clarification change once he agrees.

## Technical Context

**Language/Version**: Swift 6, SwiftPM, Command Line Tools only.

**Primary Dependencies**: none new.

**Storage**: none.

**Testing**: Core doesn't change, and its tests already cover the names and the dimming. The buttons are checked in the
built app, then by Ken.

**Target Platform**: macOS 26, Apple Silicon.

**Project Type**: desktop app.

**Performance Goals**: none beyond what zooming does now.

**Constraints**: the find bar fits in the narrowest window as it does today, and nothing is built around its place in the
toolbar, which may change with search (#41).

**Scale/Scope**: one control.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Marked's engine, Viewmaster's look | Rendering doesn't change. | Pass |
| II Viewer, not editor | Nothing is written. | Pass |
| III Core decides | Names, dimming and steps are Core's. The app only draws them. | Pass |
| IV Native Mac | AppKit's own control and symbols; both commands are in the View menu, as Apple's guidelines ask. | Pass |
| V No silent failures | A button with nothing to do is dimmed. | Pass |
| VI Tests ship with the code | No new Core behavior. The app has no test target. | Pass |
| VII Live review | [quickstart.md](quickstart.md). | Pass |
| Dependencies | None added. | Pass |
| One job per file | The new file states its job. | Pass |

Re-checked after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/009-toolbar-zoom/
├── spec.md, survey.md, research.md, plan.md, quickstart.md
└── tasks.md            (/speckit-tasks)
```

No data model or contracts: there's no new data, and no new interface in Core.

### Source Code

In the [app](../../Sources/ViewmasterApp):

| File | Change |
|---|---|
| `ZoomToolbarItem.swift` | New: the two buttons, named and dimmed as the window's page allows |
| [FolderWindowController.swift](../../Sources/ViewmasterApp/FolderWindowController.swift) | Makes the item and puts it before the find bar |

**Structure Decision**: no new target, so the survey and critique skills' Targets sections don't change.
[ARCHITECTURE.md](../../ARCHITECTURE.md) gets the module table and a decision log entry, and
[docs/spec.md](../../docs/spec.md) says the buttons exist, in the same work.

## How it fits together

- **Clicking** runs the same command as the menu, on the button's own window.
- **Names and dimming** are set again whenever the page, its size or the file changes. The names are for the tips and
  for VoiceOver.
- **Finding** hides the control and closing the find bar brings it back, from the same state that shows and hides the
  find bar. If the find bar moves out of the toolbar, that's one line to delete.

## Complexity Tracking

No violations.

## Open items for implement

- **Quick double-clicks on a picture** might lose a step, because each step starts from the size the page last
  reported. Checked in the built app. If it happens, ⌘+ has the same bug and both get the same fix.
