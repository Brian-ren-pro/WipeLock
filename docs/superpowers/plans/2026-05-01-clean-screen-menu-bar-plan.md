# Clean Screen Menu Bar Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the validated local prototype into a menu bar macOS app that starts cleaning mode on demand.

**Architecture:** Keep the existing AppKit overlay, ring, and keyboard interceptor. Add a small testable core model for menu state, then replace the launch-immediately app delegate with a status-item coordinator that owns menu items and invokes `CleaningModeController`.

**Tech Stack:** Swift 6.3, Swift Package Manager, plain Swift executable test harness, AppKit status items, CoreGraphics event taps.

---

## File Structure

- Create `Sources/CleanScreenCore/MenuBarState.swift`: pure menu state model for title/enabled state.
- Modify `Sources/CleanScreenCoreHarness/main.swift`: add red-green tests for menu state.
- Create `Sources/CleanScreenPrototype/MenuBarController.swift`: owns `NSStatusItem`, menu items, and permission/start actions.
- Modify `Sources/CleanScreenPrototype/AppDelegate.swift`: initialize menu bar controller instead of starting cleaning mode immediately.
- Modify `Sources/CleanScreenPrototype/CleaningModeController.swift`: expose `isCleaningActive` so menu state can disable Start Cleaning while active.
- Modify `README.md`: document menu bar usage and diagnostics.

## Task 1: Menu State Core

- [ ] Add failing harness tests for menu state: idle Start Cleaning enabled, active Cleaning... disabled, permission-needed title.
- [ ] Run `swift run CleanScreenCoreHarness` and verify RED because `MenuBarState` does not exist.
- [ ] Implement `MenuBarState` and `MenuBarMenuItemState`.
- [ ] Run `swift run CleanScreenCoreHarness` and verify GREEN.
- [ ] Commit `feat: add menu bar state model`.

## Task 2: Menu Bar App Entry

- [ ] Create `MenuBarController` with status item title, menu, Start Cleaning, About, Quit.
- [ ] Refactor `AppDelegate` to set `.accessory`, own `MenuBarController`, and not auto-start cleaning mode.
- [ ] Update `CleaningModeController` with a read-only active state and finish callback that refreshes menu state.
- [ ] Run `swift run CleanScreenCoreHarness && swift build`.
- [ ] Commit `feat: add menu bar app entry`.

## Task 3: Permission Guidance And Manual Smoke

- [ ] Move permission check to the Start Cleaning action.
- [ ] Keep permission alert but do not quit app when permission is missing.
- [ ] Update README with menu bar flow, permission retry, and log-count verification.
- [ ] Run `swift run CleanScreenCoreHarness && swift build`.
- [ ] Run the app for a manual smoke test if the user confirms, because it opens a menu bar app and can enter black-screen cleaning mode.
- [ ] Commit `docs: update menu bar app instructions`.
