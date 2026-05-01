# CleanScreen

Native macOS menu bar prototype for a cleaning mode that turns the screen black, blocks keyboard input, and unlocks only after a five-second pointer hold on the centered ring.

## Current Stage

This is stage B in progress: the validated cleaning engine now runs from a menu bar app entry. It is still launched through Swift Package Manager, not packaged as a signed `.app` bundle yet.

The prototype includes:

- Menu bar status item labeled `Clean`.
- Menu items for Start Cleaning, About, and Quit.
- Full-screen black overlay on the main display.
- Centered white circular unlock ring.
- Five-second hold progress on the ring.
- Green ring completion state before exit.
- Keyboard interception through a Quartz event tap.
- Accessibility permission check before entering cleaning mode.
- 120-second safety timeout for development.

## Requirements

- macOS
- Swift Package Manager through Apple Command Line Tools
- Accessibility permission for the built prototype binary when testing keyboard interception

This project does not use network access or collect keyboard contents.

## Verify Core Logic

Run the executable test harness:

```bash
swift run CleanScreenCoreHarness
```

Expected result: all core harness tests pass.

## Build

```bash
swift build
```

Expected result: the package builds without warnings or errors.

## Run Menu Bar App

```bash
swift run CleanScreenPrototype
```

The app stays in the menu bar as `Clean`. Open the menu and choose `Start Cleaning`.

If Accessibility permission is missing, macOS should prompt for access and the app shows a permission alert instead of entering cleaning mode. After granting permission in System Settings > Privacy & Security > Accessibility, choose `Start Cleaning` again.

Cleaning mode opens a full-screen black overlay with a white ring in the center. Press and hold the ring for five seconds; the ring fills as progress, turns green, then exits back to the menu bar app.

## Keyboard Interception Diagnostics

The prototype prints only aggregate diagnostics, never key contents:

```text
CleanScreenPrototype: keyboard interceptor started
CleanScreenPrototype: keyboard interceptor stopped; suppressed keyboard events: N
```

If `N` is greater than zero after pressing keys during cleaning mode, keyboard events were intercepted.

## Safety

The prototype has a 120-second automatic timeout. If the unlock interaction fails during development, wait for the timeout and the app will exit.

During normal use, do not depend on keyboard shortcuts to unlock. The intended unlock path is the pointer hold on the center ring.

## Next Stage

The next packaging step is to create a proper `.app` bundle with an app icon, bundle identifier, Info.plist metadata, and a friendlier first-run permission screen.
