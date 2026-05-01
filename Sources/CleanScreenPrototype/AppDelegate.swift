import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var cleaningModeController: CleaningModeController?
    private var menuBarController: MenuBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let controller = CleaningModeController {
            // Cleaning mode finished by ring unlock or safety timeout.
        }
        cleaningModeController = controller

        let menuBarController = MenuBarController(cleaningModeController: controller)
        self.menuBarController = menuBarController
        controller.setOnStateChanged { [weak menuBarController] in
            menuBarController?.refreshMenu()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        cleaningModeController?.stopCleaning()
    }
}
