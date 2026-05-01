import WipeLockCore
import Foundation

struct HarnessFailure: Error, CustomStringConvertible {
    let description: String
}

func expect(_ condition: @autoclosure () -> Bool, _ message: String) throws {
    if !condition() {
        throw HarnessFailure(description: message)
    }
}

func expectEqual(
    _ actual: Double,
    _ expected: Double,
    accuracy: Double,
    _ message: String
) throws {
    if abs(actual - expected) > accuracy {
        throw HarnessFailure(
            description: "\(message). Expected \(expected), got \(actual)"
        )
    }
}

func expectEqual(_ actual: String, _ expected: String, _ message: String) throws {
    if actual != expected {
        throw HarnessFailure(
            description: "\(message). Expected \(expected), got \(actual)"
        )
    }
}

func testReportsFractionalProgressWhileHoldingInsideTarget() throws {
    var tracker = UnlockHoldTracker(requiredDuration: 5)

    tracker.begin(at: 10)
    let snapshot = tracker.snapshot(at: 12, isInsideTarget: true)

    try expectEqual(
        snapshot.progress,
        0.4,
        accuracy: 0.0001,
        "progress should reflect elapsed hold duration"
    )
    try expect(!snapshot.isComplete, "snapshot should not complete before required duration")
}

func testCancelResetsProgress() throws {
    var tracker = UnlockHoldTracker(requiredDuration: 5)

    tracker.begin(at: 10)
    tracker.cancel()
    let snapshot = tracker.snapshot(at: 12, isInsideTarget: true)

    try expectEqual(snapshot.progress, 0, accuracy: 0.0001, "cancel should reset progress")
    try expect(!snapshot.isComplete, "cancelled hold should not complete")
}

func testUpdateOutsideTargetResetsHold() throws {
    var tracker = UnlockHoldTracker(requiredDuration: 5)

    tracker.begin(at: 10)
    _ = tracker.update(at: 12, isInsideTarget: false)
    let snapshot = tracker.snapshot(at: 14, isInsideTarget: true)

    try expectEqual(
        snapshot.progress,
        0,
        accuracy: 0.0001,
        "leaving the target while pressed should reset progress"
    )
    try expect(!snapshot.isComplete, "leaving the target should not complete")
}

func testProgressCapsAtOneAndCompletes() throws {
    var tracker = UnlockHoldTracker(requiredDuration: 5)

    tracker.begin(at: 10)
    let snapshot = tracker.snapshot(at: 20, isInsideTarget: true)

    try expectEqual(snapshot.progress, 1, accuracy: 0.0001, "progress should cap at 1")
    try expect(snapshot.isComplete, "hold should complete after required duration")
}

func testRequiredDurationCompletesExactlyAtThreshold() throws {
    var tracker = UnlockHoldTracker(requiredDuration: 5)

    tracker.begin(at: 10)
    let snapshot = tracker.snapshot(at: 15, isInsideTarget: true)

    try expectEqual(snapshot.progress, 1, accuracy: 0.0001, "progress should reach 1 at threshold")
    try expect(snapshot.isComplete, "hold should complete at threshold")
}

func testDefaultUnlockHoldDurationIsThreeSeconds() throws {
    try expectEqual(
        CleaningModeTiming.unlockHoldDuration,
        3,
        accuracy: 0.0001,
        "default unlock hold duration should be three seconds"
    )
}

func testKeyboardCategoriesAreSuppressedDuringCleaning() throws {
    try expect(
        KeyboardEventPolicy.shouldSuppress(.keyDown),
        "key down events should be suppressed"
    )
    try expect(
        KeyboardEventPolicy.shouldSuppress(.keyUp),
        "key up events should be suppressed"
    )
    try expect(
        KeyboardEventPolicy.shouldSuppress(.flagsChanged),
        "modifier flag changes should be suppressed"
    )
    try expect(
        KeyboardEventPolicy.shouldSuppress(.systemDefinedKeyboard),
        "system-defined keyboard events should be suppressed"
    )
}

func testPointerCategoriesAreAllowedDuringCleaning() throws {
    try expect(
        !KeyboardEventPolicy.shouldSuppress(.leftMouseDown),
        "pointer down events should stay available for ring unlock"
    )
    try expect(
        !KeyboardEventPolicy.shouldSuppress(.mouseMoved),
        "pointer move events should stay available for targeting the ring"
    )
    try expect(
        !KeyboardEventPolicy.shouldSuppress(.scrollWheel),
        "non-keyboard events should not be suppressed by keyboard policy"
    )
}

func testMenuStateShowsStartCleaningWhenIdleAndTrusted() throws {
    let state = MenuBarState(isCleaningActive: false, isAccessibilityTrusted: true)

    try expectEqual(
        state.startCleaningItem.title,
        "开始清洁",
        "trusted idle state should show localized start cleaning"
    )
    try expect(state.startCleaningItem.isEnabled, "trusted idle state should enable Start Cleaning")
}

func testMenuStateDisablesStartCleaningWhileActive() throws {
    let state = MenuBarState(isCleaningActive: true, isAccessibilityTrusted: true)

    try expectEqual(
        state.startCleaningItem.title,
        "清洁模式已启动",
        "active state should show localized cleaning state"
    )
    try expect(!state.startCleaningItem.isEnabled, "active state should disable Start Cleaning")
}

func testMenuStateShowsPermissionNeededWhenUntrusted() throws {
    let state = MenuBarState(isCleaningActive: false, isAccessibilityTrusted: false)

    try expectEqual(
        state.startCleaningItem.title,
        "授予辅助功能权限...",
        "untrusted state should guide the user to grant permission"
    )
    try expect(state.startCleaningItem.isEnabled, "permission item should remain clickable")
}

func testDockReopenShowsMainWindowWhenNoWindowsAreVisible() throws {
    let policy = DockReopenPolicy()

    try expect(
        policy.action(hasVisibleWindows: false) == .showMainWindow,
        "Dock reopen should show the main window after the user closes it"
    )
}

func testDockReopenLetsSystemHandleWhenWindowIsVisible() throws {
    let policy = DockReopenPolicy()

    try expect(
        policy.action(hasVisibleWindows: true) == .letSystemHandle,
        "Dock reopen should not create extra work when a window is already visible"
    )
}

func testPermissionRecoveryDoesNothingBeforeOpeningSettings() throws {
    let recovery = AccessibilityPermissionRecovery(relaunchAttemptThreshold: 3)

    try expect(
        recovery.nextAction(
            didOpenSettings: false,
            isTrusted: false,
            refreshAttempts: 0,
            canRelaunch: true
        ) == .finish,
        "permission recovery should stay idle before the user opens System Settings"
    )
}

func testPermissionRecoveryFinishesWhenPermissionBecomesTrusted() throws {
    let recovery = AccessibilityPermissionRecovery(relaunchAttemptThreshold: 3)

    try expect(
        recovery.nextAction(
            didOpenSettings: true,
            isTrusted: true,
            refreshAttempts: 1,
            canRelaunch: true
        ) == .finish,
        "permission recovery should finish once Accessibility is trusted"
    )
}

func testPermissionRecoveryWaitsBeforeRelaunchThreshold() throws {
    let recovery = AccessibilityPermissionRecovery(relaunchAttemptThreshold: 3)

    try expect(
        recovery.nextAction(
            didOpenSettings: true,
            isTrusted: false,
            refreshAttempts: 2,
            canRelaunch: true
        ) == .waitForSystemUpdate,
        "permission recovery should keep polling before the relaunch threshold"
    )
}

func testPermissionRecoveryRelaunchesAfterThreshold() throws {
    let recovery = AccessibilityPermissionRecovery(relaunchAttemptThreshold: 3)

    try expect(
        recovery.nextAction(
            didOpenSettings: true,
            isTrusted: false,
            refreshAttempts: 3,
            canRelaunch: true
        ) == .relaunch,
        "permission recovery should relaunch once macOS still reports untrusted after the threshold"
    )
}

let tests: [(String, () throws -> Void)] = [
    ("testReportsFractionalProgressWhileHoldingInsideTarget", testReportsFractionalProgressWhileHoldingInsideTarget),
    ("testCancelResetsProgress", testCancelResetsProgress),
    ("testUpdateOutsideTargetResetsHold", testUpdateOutsideTargetResetsHold),
    ("testProgressCapsAtOneAndCompletes", testProgressCapsAtOneAndCompletes),
    ("testRequiredDurationCompletesExactlyAtThreshold", testRequiredDurationCompletesExactlyAtThreshold),
    ("testDefaultUnlockHoldDurationIsThreeSeconds", testDefaultUnlockHoldDurationIsThreeSeconds),
    ("testKeyboardCategoriesAreSuppressedDuringCleaning", testKeyboardCategoriesAreSuppressedDuringCleaning),
    ("testPointerCategoriesAreAllowedDuringCleaning", testPointerCategoriesAreAllowedDuringCleaning),
    ("testMenuStateShowsStartCleaningWhenIdleAndTrusted", testMenuStateShowsStartCleaningWhenIdleAndTrusted),
    ("testMenuStateDisablesStartCleaningWhileActive", testMenuStateDisablesStartCleaningWhileActive),
    ("testMenuStateShowsPermissionNeededWhenUntrusted", testMenuStateShowsPermissionNeededWhenUntrusted),
    ("testDockReopenShowsMainWindowWhenNoWindowsAreVisible", testDockReopenShowsMainWindowWhenNoWindowsAreVisible),
    ("testDockReopenLetsSystemHandleWhenWindowIsVisible", testDockReopenLetsSystemHandleWhenWindowIsVisible),
    ("testPermissionRecoveryDoesNothingBeforeOpeningSettings", testPermissionRecoveryDoesNothingBeforeOpeningSettings),
    ("testPermissionRecoveryFinishesWhenPermissionBecomesTrusted", testPermissionRecoveryFinishesWhenPermissionBecomesTrusted),
    ("testPermissionRecoveryWaitsBeforeRelaunchThreshold", testPermissionRecoveryWaitsBeforeRelaunchThreshold),
    ("testPermissionRecoveryRelaunchesAfterThreshold", testPermissionRecoveryRelaunchesAfterThreshold)
]

var failures: [String] = []

for (name, test) in tests {
    do {
        try test()
        print("PASS \(name)")
    } catch {
        failures.append("FAIL \(name): \(error)")
    }
}

if failures.isEmpty {
    print("All \(tests.count) core harness tests passed")
} else {
    failures.forEach { print($0) }
    exit(1)
}
