import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var cleaningModeController: CleaningModeController?
    private var menuBarController: MenuBarController?
    private var mainWindowController: MainWindowController?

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
            onGrantAccess: {
                _ = KeyboardInterceptor.isAccessibilityTrusted(prompt: true)
                Self.openAccessibilitySettings()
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
        cleaningModeController?.stopCleaning()
    }

    private func startCleaning() {
        guard let cleaningModeController else {
            return
        }

        if !KeyboardInterceptor.isAccessibilityTrusted(prompt: true) {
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
        """
        alert.addButton(withTitle: "打开设置")
        alert.addButton(withTitle: "稍后")

        if alert.runModal() == .alertFirstButtonReturn {
            Self.openAccessibilitySettings()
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
}
