import AppKit
import WipeLockCore

@MainActor
final class MenuBarController: NSObject {
    private let statusItem: NSStatusItem
    private let cleaningModeController: CleaningModeController
    private let onStartCleaning: () -> Void
    private let onShowWindow: () -> Void
    private let showWindowItem = NSMenuItem()
    private let startCleaningItem = NSMenuItem()
    private let aboutItem = NSMenuItem()
    private let quitItem = NSMenuItem()

    init(
        cleaningModeController: CleaningModeController,
        onStartCleaning: @escaping () -> Void,
        onShowWindow: @escaping () -> Void
    ) {
        self.cleaningModeController = cleaningModeController
        self.onStartCleaning = onStartCleaning
        self.onShowWindow = onShowWindow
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
        statusItem.button?.title = "WipeLock"
        statusItem.button?.toolTip = "WipeLock cleaning mode"
    }

    private func configureMenu() {
        let menu = NSMenu()

        showWindowItem.title = "Open WipeLock"
        showWindowItem.target = self
        showWindowItem.action = #selector(showWindow)
        menu.addItem(showWindowItem)

        menu.addItem(.separator())

        startCleaningItem.target = self
        startCleaningItem.action = #selector(startCleaning)
        menu.addItem(startCleaningItem)

        menu.addItem(.separator())

        aboutItem.title = "About WipeLock"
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

    @objc private func showWindow() {
        onShowWindow()
    }

    @objc private func startCleaning() {
        onStartCleaning()
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "WipeLock"
        alert.informativeText = "Black-screen cleaning mode with keyboard lock and five-second ring unlock."
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    @objc private func quit() {
        cleaningModeController.stopCleaning()
        NSApp.terminate(nil)
    }

}
