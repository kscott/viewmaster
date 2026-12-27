# Feature Specification: Zoom buttons in the toolbar

**Feature Branch**: `issue-120`

**Created**: 2026-12-27

**Status**: Draft

**Input**: Issue #120, milestone "Look and feel". Ken, 2026-12-27: "toolbar gets zoom +/- buttons to match macos for
supported file types".

## Scope

**In:** a Zoom Out and a Zoom In button in the window's toolbar, doing what ⌘− and ⌘+ already do.

**Out:** any change to what zooming does or how far it goes; buttons for Actual Size and Zoom to Fit, which stay in
the View menu with ⌘0 and ⌘9; pinching on the trackpad; letting Ken rearrange the toolbar; HTML pages (#112) and PDFs
(#58), which will use these same buttons when they're built.

## Clarifications

### Session 2026-12-27

- Q: Do Actual Size and Zoom to Fit get buttons too? → A: No, only zoom out and zoom in. Apple's toolbar guidelines
  advise against a button for every menu item, and Zoom to Fit would be dimmed for all text.
- Q: What happens when the window is too narrow for the buttons? → A: They collapse into the toolbar's own » menu, as
  Apple's guidelines describe for common controls.
- Q: Will HTML pages use the same buttons? → A: Yes, once #112 is built. There they zoom the whole page, as settled in
  that issue ("html acts like a browser").
- Q: A plain − and +, or an icon? → A: "magnifying glasses please".

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Zoom with the mouse (Priority: P1)

Ken is reading with his hand on the mouse. He clicks a button to make the page larger, and clicks again until it's
right.

**Why this priority**: it's the whole request.

**Independent Test**: click both buttons with a photo showing, then with a note showing.

**Acceptance Scenarios**:

1. **Given** a picture is showing, **When** he clicks Zoom In or Zoom Out, **Then** it steps larger or smaller
   exactly as ⌘+ or ⌘− would.
2. **Given** a note, code, a table or plain text is showing, **When** he clicks either button, **Then** the text
   steps larger or smaller exactly as ⌘+ or ⌘− would.
3. **Given** he rests the pointer on a button, **When** its tip appears, **Then** it says what the View menu calls
   the same command for the page showing: "Zoom In" for a picture, "Make Text Bigger" for text.

---

### User Story 2 - See when there's nothing to zoom (Priority: P2)

He can tell from the buttons whether the page can go any larger or smaller.

**Why this priority**: a button that does nothing when clicked looks broken.

**Independent Test**: zoom all the way in, then all the way out, then pick a file that can't be shown.

**Acceptance Scenarios**:

1. **Given** the page is as large as it goes, **When** he looks at the buttons, **Then** Zoom In is dimmed and Zoom
   Out isn't; as small as it goes, the reverse.
2. **Given** nothing that can be zoomed is showing (no file picked, or one with no preview), **When** he looks at the
   buttons, **Then** both are dimmed.
3. **Given** he moves from one file to another, **When** the new one shows, **Then** the buttons match it.

---

### User Story 3 - Find still fits (Priority: P2)

He presses ⌘F in a narrow window and the find bar opens in the toolbar, as it does now.

**Why this priority**: the find bar was made to fit the narrowest window (#95), and the buttons take some of that room.

**Independent Test**: make the window as narrow as it goes, with the sidebar showing, and press ⌘F.

**Acceptance Scenarios**:

1. **Given** the narrowest window, **When** he presses ⌘F, **Then** the whole find bar shows and the arrows stay
   where they are.
2. **Given** there isn't room for the find bar and the zoom buttons, **When** the find bar opens, **Then** the zoom
   buttons move into the toolbar's » menu, where they still work, and they come back when it closes.

---

### Edge Cases

- A picture that hasn't finished loading: both buttons are dimmed until it has, as the menu items are.
- Several windows open: each window's buttons act on that window, in front or not.
- The page is zoomed from the keyboard or the menu: the buttons dim and undim along with it.
- Full screen: the buttons slide in and out with the rest of the toolbar.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Every folder window's toolbar MUST have a Zoom Out and a Zoom In button, side by side in that order, as
  one control in the style of the Back and Forward arrows. They MUST show the Mac's own magnifying glass symbols, with
  a minus and a plus.
- **FR-002**: The buttons MUST be at the right end of the toolbar. While finding, the find bar is to their right.
- **FR-003**: Each button MUST do exactly what its View menu item does to the page in its own window.
- **FR-004**: Each button MUST be dimmed whenever its menu item would be for that window, and never otherwise.
- **FR-005**: Each button MUST have a tip and a VoiceOver name that match its menu item's wording.
- **FR-006**: In every window size allowed, opening the find bar MUST show all of it and MUST NOT move or hide the
  arrows. When there isn't room for both, the zoom buttons MUST collapse into the toolbar's » menu and work from there.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For every kind of page Viewmaster shows, one click gives the same size as one press of the shortcut.
- **SC-002**: The find bar fits in the narrowest window, sidebar showing, as it did before the buttons.
- **SC-003**: Ken reviews it live and says it's what he wants.

## Assumptions

Claude's choices, for Ken to confirm or change:

- "Supported file types" means whatever ⌘+ and ⌘− already work on, text included.
- The buttons stay in place, dimmed, when there's nothing to zoom, as the arrows do. They don't come and go.
- This builds on the zooming in Image files (#115) and merges after it.
