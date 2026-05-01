# WipeLock v0.1.0

WipeLock is a small macOS utility for cleaning your screen and keyboard without accidental input.

## What It Does

- Opens a polished native Mac app window.
- Starts a black-screen cleaning mode.
- Blocks keyboard input while cleaning mode is active.
- Leaves pointer input available for the center unlock ring.
- Unlocks only after a five-second hold on the ring.

## Install

1. Download `WipeLock.dmg`.
2. Open the DMG.
3. Drag `WipeLock.app` into Applications.
4. Launch WipeLock.

## First Open Notice

This early build is not signed or notarized with an Apple Developer ID. macOS may say it cannot verify the developer.

To open it:

1. Right-click `WipeLock.app`.
2. Choose Open.
3. Confirm Open again if macOS asks.

WipeLock also needs Accessibility permission so it can block keyboard input during cleaning mode:

System Settings > Privacy & Security > Accessibility > enable WipeLock.

## Privacy

WipeLock does not collect keyboard contents. It only blocks keyboard events while cleaning mode is active.
