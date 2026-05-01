# Clean Screen Prototype Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the stage A local runnable native macOS prototype for black-screen cleaning mode with a five-second hold-to-unlock ring and keyboard interception.

**Architecture:** Use a Swift Package with a small testable core module and an AppKit executable target. Keep timing and input policy logic pure and covered by Swift tests; keep macOS UI and event-tap code in thin adapters around that core.

**Tech Stack:** Swift 6.3, Swift Package Manager, XCTest, AppKit, CoreGraphics Quartz event taps.

---

## File Structure

- Create `Package.swift`: SwiftPM package definition with `CleanScreenCore`, `CleanScreenPrototype`, and `CleanScreenCoreTests`.
- Create `Sources/CleanScreenCore/UnlockHoldTracker.swift`: pure state machine for five-second hold progress, cancellation, and completion.
- Create `Sources/CleanScreenCore/KeyboardEventPolicy.swift`: pure classifier for whether an event category should be suppressed in cleaning mode.
- Create `Tests/CleanScreenCoreTests/UnlockHoldTrackerTests.swift`: TDD coverage for progress, cancellation, moving outside the ring, and completion.
- Create `Tests/CleanScreenCoreTests/KeyboardEventPolicyTests.swift`: TDD coverage for keyboard suppression versus pointer allowance.
- Create `Sources/CleanScreenPrototype/AppDelegate.swift`: starts the prototype app, checks permissions, starts cleaning mode, and owns lifecycle.
- Create `Sources/CleanScreenPrototype/CleaningModeController.swift`: coordinates overlay and keyboard interceptor start/stop.
- Create `Sources/CleanScreenPrototype/OverlayWindowController.swift`: owns the full-screen black window.
- Create `Sources/CleanScreenPrototype/UnlockRingView.swift`: draws the ring and reports hold progress to the controller.
- Create `Sources/CleanScreenPrototype/KeyboardInterceptor.swift`: installs and removes the `CGEventTap`.
- Create `Sources/CleanScreenPrototype/main.swift`: AppKit entry point.
- Create `README.md`: local run instructions, Accessibility permission note, and prototype escape behavior.

## Task 1: Swift Package Skeleton

**Files:**
- Create: `Package.swift`
- Create: `Sources/CleanScreenCore/CleanScreenCore.swift`

- [ ] **Step 1: Add package skeleton**

Create a Swift package with a library target and executable target, but no feature behavior yet.

- [ ] **Step 2: Verify package resolves**

Run: `swift package describe`

Expected: package lists `CleanScreenCore`, `CleanScreenPrototype`, and `CleanScreenCoreTests`.

- [ ] **Step 3: Commit**

Run:

```bash
git add Package.swift Sources/CleanScreenCore/CleanScreenCore.swift
git commit -m "chore: add Swift package skeleton"
```

## Task 2: Hold-To-Unlock Core

**Files:**
- Create: `Tests/CleanScreenCoreTests/UnlockHoldTrackerTests.swift`
- Create: `Sources/CleanScreenCore/UnlockHoldTracker.swift`

- [ ] **Step 1: Write failing progress test**

Test that a tracker with a five-second duration reports `0.4` progress two seconds after `begin(at:)`.

- [ ] **Step 2: Run test and verify RED**

Run: `swift test --filter UnlockHoldTrackerTests`

Expected: FAIL because `UnlockHoldTracker` does not exist.

- [ ] **Step 3: Implement minimal tracker**

Add `UnlockHoldTracker` with `begin(at:)`, `update(at:isInsideTarget:)`, `cancel()`, and `snapshot(at:isInsideTarget:)`.

- [ ] **Step 4: Run test and verify GREEN**

Run: `swift test --filter UnlockHoldTrackerTests`

Expected: PASS.

- [ ] **Step 5: Add failing cancellation and completion tests**

Cover early release reset, pointer leaving target reset, progress capped at `1.0`, and `isComplete == true` after five seconds.

- [ ] **Step 6: Run tests and verify RED**

Run: `swift test --filter UnlockHoldTrackerTests`

Expected: FAIL for newly missing behavior.

- [ ] **Step 7: Implement minimal cancellation and completion behavior**

Update the tracker without adding UI-specific code.

- [ ] **Step 8: Run tests and verify GREEN**

Run: `swift test --filter UnlockHoldTrackerTests`

Expected: PASS.

- [ ] **Step 9: Commit**

Run:

```bash
git add Sources/CleanScreenCore/UnlockHoldTracker.swift Tests/CleanScreenCoreTests/UnlockHoldTrackerTests.swift
git commit -m "feat: add hold-to-unlock tracker"
```

## Task 3: Keyboard Event Policy Core

**Files:**
- Create: `Tests/CleanScreenCoreTests/KeyboardEventPolicyTests.swift`
- Create: `Sources/CleanScreenCore/KeyboardEventPolicy.swift`

- [ ] **Step 1: Write failing policy tests**

Test that keyboard categories are suppressed and pointer categories are allowed.

- [ ] **Step 2: Run test and verify RED**

Run: `swift test --filter KeyboardEventPolicyTests`

Expected: FAIL because `KeyboardEventPolicy` does not exist.

- [ ] **Step 3: Implement minimal policy**

Add a small enum for `cleaningInputEventCategory` and a policy method that returns whether an event should be suppressed.

- [ ] **Step 4: Run tests and verify GREEN**

Run: `swift test --filter KeyboardEventPolicyTests`

Expected: PASS.

- [ ] **Step 5: Commit**

Run:

```bash
git add Sources/CleanScreenCore/KeyboardEventPolicy.swift Tests/CleanScreenCoreTests/KeyboardEventPolicyTests.swift
git commit -m "feat: add keyboard event policy"
```

## Task 4: AppKit Overlay And Ring

**Files:**
- Create: `Sources/CleanScreenPrototype/main.swift`
- Create: `Sources/CleanScreenPrototype/AppDelegate.swift`
- Create: `Sources/CleanScreenPrototype/CleaningModeController.swift`
- Create: `Sources/CleanScreenPrototype/OverlayWindowController.swift`
- Create: `Sources/CleanScreenPrototype/UnlockRingView.swift`

- [ ] **Step 1: Add executable app shell**

Create an AppKit entry point and app delegate that starts cleaning mode after launch.

- [ ] **Step 2: Add overlay window**

Create a borderless full-screen black `NSWindow` on the main screen at a high window level.

- [ ] **Step 3: Add ring view**

Draw a centered white ring. During pointer hold inside the ring, update progress using `UnlockHoldTracker`; on completion, turn green and call `stopCleaning()`.

- [ ] **Step 4: Run build**

Run: `swift build`

Expected: PASS.

- [ ] **Step 5: Commit**

Run:

```bash
git add Sources/CleanScreenPrototype/main.swift Sources/CleanScreenPrototype/AppDelegate.swift Sources/CleanScreenPrototype/CleaningModeController.swift Sources/CleanScreenPrototype/OverlayWindowController.swift Sources/CleanScreenPrototype/UnlockRingView.swift
git commit -m "feat: add prototype overlay unlock UI"
```

## Task 5: Keyboard Interceptor

**Files:**
- Create: `Sources/CleanScreenPrototype/KeyboardInterceptor.swift`
- Modify: `Sources/CleanScreenPrototype/CleaningModeController.swift`
- Modify: `Sources/CleanScreenPrototype/AppDelegate.swift`

- [ ] **Step 1: Implement event tap adapter**

Use `CGEvent.tapCreate` to suppress key down, key up, flags changed, and system-defined keyboard/media-key events while cleaning mode is active. Do not log key contents.

- [ ] **Step 2: Add permission handling**

If Accessibility permission is not trusted, do not enter cleaning mode. Show a small alert explaining that Accessibility access is required.

- [ ] **Step 3: Add prototype safety timeout**

Use a conservative timeout, such as 120 seconds, so development builds cannot trap the user.

- [ ] **Step 4: Run tests and build**

Run: `swift test && swift build`

Expected: PASS.

- [ ] **Step 5: Commit**

Run:

```bash
git add Sources/CleanScreenPrototype/KeyboardInterceptor.swift Sources/CleanScreenPrototype/CleaningModeController.swift Sources/CleanScreenPrototype/AppDelegate.swift
git commit -m "feat: add keyboard interception"
```

## Task 6: README And Manual Verification

**Files:**
- Create: `README.md`

- [ ] **Step 1: Document run flow**

Document `swift run CleanScreenPrototype`, Accessibility permission setup, five-second hold unlock, and prototype timeout.

- [ ] **Step 2: Run automated verification**

Run: `swift test && swift build`

Expected: PASS.

- [ ] **Step 3: Run prototype smoke test**

Run: `swift run CleanScreenPrototype`

Expected: the app launches; if Accessibility permission is missing, it shows permission guidance; if permission is granted, it enters cleaning mode.

- [ ] **Step 4: Commit**

Run:

```bash
git add README.md
git commit -m "docs: add prototype run instructions"
```
