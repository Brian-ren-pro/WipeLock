# Clean Screen Design

## Goal

Build a macOS cleaning utility that lets the user clean the screen and keyboard without accidental input. Cleaning mode should make the screen black, block keyboard input, and expose only one deliberate unlock target: a small white circular ring in the center of the screen. The user unlocks by pressing and holding the ring with the trackpad or mouse for five seconds. During the hold, the ring fills as a progress indicator. When the hold completes, the ring turns green, keyboard input is restored, and the screen returns to normal.

The project will be built in two stages:

1. A local runnable native prototype that proves the full-screen overlay, input interception, and hold-to-unlock interaction.
2. A packaged macOS menu bar app that reuses the prototype core and adds polish, permissions guidance, and safe defaults.

## Existing Tools And Gap

Several macOS utilities already solve parts of this problem:

- KeyboardCleanTool blocks keyboard input for cleaning.
- Kleanly and similar apps provide black overlays and input-disabling cleaning modes.
- App Store utilities such as Keyboard Lock App lock keyboard, mouse, and trackpad and unlock with a shortcut.

The gap is the unlock interaction. This app should avoid keyboard shortcuts during cleaning and avoid broad trackpad gestures that can be triggered accidentally. The only intended unlock path is a visible center ring with a five-second long press.

## Prototype Scope

The prototype should be a native macOS app or executable written in Swift using AppKit. It should avoid Electron or web wrappers because the core behavior depends on macOS input interception and window behavior.

The prototype must include:

- A full-screen black overlay window above normal app windows.
- A centered white circular ring.
- A five-second pointer down hold on the ring to unlock.
- Ring progress during the hold.
- Ring turns green on completion.
- Keyboard events are intercepted while cleaning mode is active.
- Releasing early, moving outside the ring, or losing the hold resets progress.
- A reliable local escape path during development so the prototype cannot trap the user.

The prototype does not need:

- Menu bar packaging.
- App icon and branding.
- Preferences UI.
- Auto-update.
- App Store readiness.

## Formal App Scope

The formal app should wrap the same cleaning-mode engine in a menu bar app.

The formal app should include:

- Menu bar item with Start Cleaning, About, and Quit.
- Clear Accessibility permission guidance, because keyboard interception requires macOS privacy approval.
- A first-run state that explains why Accessibility access is needed.
- A cleaning session controller shared with the prototype.
- Conservative safe exit behavior, such as an optional maximum session timeout.
- No network access and no account system.

The formal app can later add:

- Configurable hold duration.
- Multi-monitor support options.
- Optional countdown before cleaning mode starts.
- Optional audible or haptic feedback if technically available.

## Architecture

Use three main boundaries.

`CleaningModeController` owns the active/inactive state. It starts and stops the overlay, keyboard interceptor, and unlock interaction. It is the single place that decides whether cleaning mode is active.

`OverlayWindowController` owns the full-screen black window and ring view. It draws the centered ring, updates hold progress, changes the ring to green when complete, and forwards pointer events to the unlock interaction.

`KeyboardInterceptor` owns the low-level event tap. It installs a `CGEventTap` while cleaning mode is active and suppresses keyboard-related events. It should avoid logging key contents. If the event tap cannot be created, the app should fail closed by not entering cleaning mode and showing a permission/help state.

## Interaction Details

When cleaning mode starts:

1. The app opens the black overlay.
2. The white ring appears at screen center.
3. Keyboard interception starts.
4. Pointer input is still allowed so the user can target the ring.

During unlock:

1. Pointer down inside the ring starts the five-second timer.
2. The ring fills clockwise as progress.
3. If the pointer is released before five seconds, progress resets.
4. If the pointer leaves the ring while pressed, progress resets.
5. At five seconds, the ring turns green and cleaning mode exits.

Development escape:

The prototype should keep at least one escape hatch that is documented in the code and easy to remove or hide in the formal app. A practical option is a maximum session timeout during prototype testing. A second option is allowing a special debug-only key combination before the keyboard interceptor is enabled, but the default product interaction should not depend on keyboard unlocking.

## Permissions

Keyboard interception on macOS requires Accessibility permission for a native app using Quartz event taps. The app must not silently fail. If permission is missing, it should show a small normal window or alert explaining how to enable Accessibility access in System Settings.

The app should not request unnecessary permissions. It should not collect keystrokes, store input content, or transmit anything.

## Error Handling

If Accessibility permission is missing:

- Do not enter cleaning mode.
- Explain the missing permission.
- Offer a way to retry after the user grants access.

If the event tap is disabled by macOS:

- Stop cleaning mode and restore normal UI.
- In the formal app, show a short error from the menu bar app.

If the overlay fails to appear:

- Do not enable keyboard interception.
- Keep the app in normal mode.

## Testing

Prototype verification:

- Launches successfully from the local project.
- Opens a black full-screen overlay.
- Draws the centered ring.
- Shows smooth progress for a five-second hold.
- Resets progress on early release.
- Exits after a completed hold.
- Does not allow normal typing while active once Accessibility permission is granted.
- Does not trap the user if permission is missing.

Formal app verification:

- Starts from the menu bar.
- Guides the user through Accessibility permission.
- Enters and exits cleaning mode repeatedly.
- Quits cleanly.
- Keeps all behavior local.

## Open Decisions

- Whether the prototype should support all connected displays immediately or only the main display.
- Whether the formal app should keep a maximum session timeout by default.
- Whether the ring should hide the cursor while cleaning or leave it visible for easier targeting.
