import AppKit
import CleanScreenCore

@MainActor
final class MenuBarController: NSObject {
    private let statusItem: NSStatusItem
    private let cleaningModeController: CleaningModeController
    private let startCleaningItem = NSMenuItem()
    private let aboutItem = NSMenuItem()
    private let quitItem = NSMenuItem()

    init(cleaningModeController: CleaningModeController) {
        self.cleaningModeController = cleaningModeController
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        super.init()

        configureStatusItem()
        configureMenu()
        refreshMenu()
    }

    func refreshMenu() {
        let state = MenuBarState(
            isCleaningActive: cleaningModeController.isCleaningActive,
            isAccessibilityTrusted: KeyboardInterceptor.isAccessibilityTrusted(prompt: false)
        )

        startCleaningItem.title = state.startCleaningItem.title
        startCleaningItem.isEnabled = state.startCleaningItem.isEnabled
    }

    private func configureStatusItem() {
        statusItem.button?.title = "Clean"
        statusItem.button?.toolTip = "Clean screen mode"
    }

    private func configureMenu() {
        let menu = NSMenu()

        startCleaningItem.target = self
        startCleaningItem.action = #selector(startCleaning)
        menu.addItem(startCleaningItem)

        menu.addItem(.separator())

        aboutItem.title = "About CleanScreen"
        aboutItem.target = self
        aboutItem.action = #selector(showAbout)
        menu.addItem(aboutItem)

        quitItem.title = "Quit"
        quitItem.target = self
        quitItem.action = #selector(quit)
        quitItem.keyEquivalent = "q"
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func startCleaning() {
        if !KeyboardInterceptor.isAccessibilityTrusted(prompt: true) {
            showPermissionAlert()
            refreshMenu()
            return
        }

        do {
            try cleaningModeController.startCleaning()
            refreshMenu()
        } catch {
            showStartupFailureAlert(error)
            refreshMenu()
        }
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "CleanScreen"
        alert.informativeText = "Black-screen cleaning mode with keyboard lock and five-second ring unlock."
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    @objc private func quit() {
        cleaningModeController.stopCleaning()
        NSApp.terminate(nil)
    }

    private func showPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = """
        CleanScreen needs Accessibility access to block keyboard input during cleaning mode.

        Open System Settings > Privacy & Security > Accessibility, allow this app, then choose Start Cleaning again.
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
