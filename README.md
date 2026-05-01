# WipeLock

Native macOS utility for cleaning your screen and keyboard without accidental input. WipeLock turns the screen black, blocks keyboard input, and unlocks only after a five-second pointer hold on the centered ring.

## Current Stage

This is an early downloadable build. It produces a native `WipeLock.app` and `WipeLock.dmg`, but it is not signed or notarized with an Apple Developer ID yet.

WipeLock includes:

- A polished native main window.
- Menu bar shortcut entry.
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
swift run WipeLockCoreHarness
```

Expected result: all core harness tests pass.

## Build

```bash
swift build
```

Expected result: the package builds without warnings or errors.

## Build App And DMG

```bash
scripts/build-dmg.sh
```

Expected result:

- `build/WipeLock.app`
- `build/WipeLock.dmg`

## Run During Development

```bash
swift run WipeLockPrototype
```

The app opens a native WipeLock window and also keeps a menu bar shortcut. Click `Start Cleaning` to enter cleaning mode.

If Accessibility permission is missing, macOS should prompt for access and the app shows a permission alert instead of entering cleaning mode. After granting permission in System Settings > Privacy & Security > Accessibility, choose `Start Cleaning` again.

Cleaning mode opens a full-screen black overlay with a white ring in the center. Press and hold the ring for five seconds; the ring fills as progress, turns green, then exits back to the menu bar app.

## Keyboard Interception Diagnostics

The prototype prints only aggregate diagnostics, never key contents:

```text
WipeLock: keyboard interceptor started
WipeLock: keyboard interceptor stopped; suppressed keyboard events: N
```

If `N` is greater than zero after pressing keys during cleaning mode, keyboard events were intercepted.

## Safety

The prototype has a 120-second automatic timeout. If the unlock interaction fails during development, wait for the timeout and the app will exit.

During normal use, do not depend on keyboard shortcuts to unlock. The intended unlock path is the pointer hold on the center ring.

## Unsigned Build Notice

This early GitHub build is not notarized. macOS may show "cannot verify developer" on first launch. To open it, right-click `WipeLock.app`, choose Open, then confirm.

## Release Notes

Draft release notes live in `docs/github-release-notes-v0.1.0.md`.
