# CleanScreenPrototype

Native macOS prototype for a cleaning mode that turns the screen black, blocks keyboard input, and unlocks only after a five-second pointer hold on the centered ring.

## Current Stage

This is stage A: a local runnable prototype. It is intentionally not packaged as a polished menu bar app yet.

The prototype includes:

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

## Run Prototype

```bash
swift run CleanScreenPrototype
```

If Accessibility permission is missing, macOS should prompt for access and the prototype shows a permission alert instead of entering cleaning mode.

After granting permission in System Settings > Privacy & Security > Accessibility, run the command again. Cleaning mode opens a full-screen black overlay with a white ring in the center. Press and hold the ring for five seconds; the ring fills as progress, turns green, then exits.

## Safety

The prototype has a 120-second automatic timeout. If the unlock interaction fails during development, wait for the timeout and the app will exit.

During normal use, do not depend on keyboard shortcuts to unlock. The intended unlock path is the pointer hold on the center ring.

## Next Stage

Stage B should wrap this engine in a macOS menu bar app with a persistent status item, a first-run permissions screen, app icon, and app packaging.
