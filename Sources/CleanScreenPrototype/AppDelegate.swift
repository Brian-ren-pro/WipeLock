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
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = """
        WipeLock needs Accessibility access to block keyboard input during cleaning mode.

        Open System Settings > Privacy & Security > Accessibility, allow WipeLock, then choose Start Cleaning again.
        """
        alert.addButton(withTitle: "Open Settings")
        alert.addButton(withTitle: "Not Now")

        if alert.runModal() == .alertFirstButtonReturn {
            Self.openAccessibilitySettings()
        }
    }

    private func showStartupFailureAlert(_ error: Error) {
        let alert = NSAlert(error: error)
        alert.messageText = "Could Not Start Cleaning Mode"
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
