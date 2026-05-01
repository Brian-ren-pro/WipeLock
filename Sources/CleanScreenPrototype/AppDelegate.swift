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
        controller.startCleaning()
    }

    func applicationWillTerminate(_ notification: Notification) {
        cleaningModeController?.stopCleaning()
    }
}
