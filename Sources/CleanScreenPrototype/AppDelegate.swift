import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var cleaningModeController: CleaningModeController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.activate(ignoringOtherApps: true)

        let controller = CleaningModeController {
            NSApp.terminate(nil)
        }
        cleaningModeController = controller

        guard KeyboardInterceptor.isAccessibilityTrusted(prompt: true) else {
            showPermissionAlert()
            NSApp.terminate(nil)
            return
        }

        do {
            try controller.startCleaning()
        } catch {
            showStartupFailureAlert(error)
            NSApp.terminate(nil)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        cleaningModeController?.stopCleaning()
    }

    private func showPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = """
        CleanScreenPrototype needs Accessibility access to block keyboard input during cleaning mode.

        Open System Settings > Privacy & Security > Accessibility, allow this prototype, then run it again.
        """
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    private func showStartupFailureAlert(_ error: Error) {
        let alert = NSAlert(error: error)
        alert.messageText = "Could Not Start Cleaning Mode"
        alert.runModal()
    }
}
