import AppKit
import WipeLockCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var cleaningModeController: CleaningModeController?
    private var menuBarController: MenuBarController?
    private var mainWindowController: MainWindowController?
    private let dockReopenPolicy = DockReopenPolicy()
    private let permissionRecovery = AccessibilityPermissionRecovery()
    private var didOpenAccessibilitySettings = false
    private var permissionRefreshAttempts = 0
    private var permissionRefreshTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)

        let controller = CleaningModeController {
            // Cleaning mode finished by ring unlock or safety timeout.
        }
        cleaningModeController = controller

        let mainWindowController = MainWindowController(
            cleaningModeController: controller,
            onStartCleaning: { [weak self] in
                self?.startCleaning()
            },
            onGrantAccess: { [weak self] in
                self?.openAccessibilitySettingsFromUserAction()
            }
        )
        self.mainWindowController = mainWindowController

        let menuBarController = MenuBarController(
            cleaningModeController: controller,
            onStartCleaning: { [weak self] in
                self?.startCleaning()
            },
            onShowWindow: { [weak mainWindowController] in
                mainWindowController?.show()
            }
        )
        self.menuBarController = menuBarController
        controller.setOnStateChanged { [weak menuBarController] in
            menuBarController?.refreshMenu()
            self.mainWindowController?.refresh()
        }

        mainWindowController.show()
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopPermissionRecoveryTimer()
        cleaningModeController?.stopCleaning()
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        refreshSurfaces()

        if didOpenAccessibilitySettings {
            startPermissionRecoveryTimer()
        }
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        switch dockReopenPolicy.action(hasVisibleWindows: flag) {
        case .letSystemHandle:
            return true
        case .showMainWindow:
            mainWindowController?.show()
            return false
        }
    }

    private func startCleaning() {
        guard let cleaningModeController else {
            return
        }

        if !KeyboardInterceptor.isAccessibilityTrusted(prompt: false) {
            showPermissionAlert()
            refreshSurfaces()
            return
        }

        do {
            try cleaningModeController.startCleaning()
            refreshSurfaces()
        } catch {
            showStartupFailureAlert(error)
            refreshSurfaces()
        }
    }

    private func refreshSurfaces() {
        menuBarController?.refreshMenu()
        mainWindowController?.refresh()
    }

    private func showPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = "需要辅助功能权限"
        alert.informativeText = """
        WipeLock 需要辅助功能权限，才能在清洁模式中拦截键盘输入。

        请在“系统设置 > 隐私与安全性 > 辅助功能”中允许 WipeLock，然后重新开始清洁。

        如果系统设置中已经开启但仍看到此提示，请移除旧的 WipeLock 条目，再重新添加当前 App。
        """
        alert.addButton(withTitle: "打开设置")
        alert.addButton(withTitle: "稍后")

        if alert.runModal() == .alertFirstButtonReturn {
            openAccessibilitySettingsFromUserAction()
        }
    }

    private func showStartupFailureAlert(_ error: Error) {
        let alert = NSAlert(error: error)
        alert.messageText = "无法启动清洁模式"
        alert.runModal()
    }

    private static func openAccessibilitySettings() {
        guard let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        ) else {
            return
        }

        NSWorkspace.shared.open(url)
    }

    private func openAccessibilitySettingsFromUserAction() {
        didOpenAccessibilitySettings = true
        permissionRefreshAttempts = 0
        stopPermissionRecoveryTimer()
        Self.openAccessibilitySettings()
    }

    private func startPermissionRecoveryTimer() {
        guard permissionRefreshTimer == nil else {
            return
        }

        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.advancePermissionRecovery()
            }
        }
        timer.tolerance = 0.15
        permissionRefreshTimer = timer
        RunLoop.main.add(timer, forMode: .common)
        advancePermissionRecovery()
    }

    private func stopPermissionRecoveryTimer() {
        permissionRefreshTimer?.invalidate()
        permissionRefreshTimer = nil
    }

    private func advancePermissionRecovery() {
        let isTrusted = KeyboardInterceptor.isAccessibilityTrusted(prompt: false)
        refreshSurfaces()

        let action = permissionRecovery.nextAction(
            didOpenSettings: didOpenAccessibilitySettings,
            isTrusted: isTrusted,
            refreshAttempts: permissionRefreshAttempts,
            canRelaunch: canRelaunchForPermissionRecovery
        )

        switch action {
        case .waitForSystemUpdate:
            permissionRefreshAttempts += 1
        case .finish:
            didOpenAccessibilitySettings = false
            permissionRefreshAttempts = 0
            stopPermissionRecoveryTimer()
        case .relaunch:
            didOpenAccessibilitySettings = false
            permissionRefreshAttempts = 0
            stopPermissionRecoveryTimer()
            relaunchApp()
        }
    }

    private var canRelaunchForPermissionRecovery: Bool {
        Bundle.main.bundleURL.pathExtension == "app"
    }

    private func relaunchApp() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = ["-n", Bundle.main.bundleURL.path]

        do {
            try process.run()
            NSApp.terminate(nil)
        } catch {
            refreshSurfaces()
        }
    }
}
