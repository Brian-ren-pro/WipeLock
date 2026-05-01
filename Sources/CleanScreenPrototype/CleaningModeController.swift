import AppKit

@MainActor
final class CleaningModeController {
    private let onFinished: () -> Void
    private var overlayWindowController: OverlayWindowController?
    private var isCleaning = false

    init(onFinished: @escaping () -> Void) {
        self.onFinished = onFinished
    }

    func startCleaning() {
        guard !isCleaning else {
            return
        }

        let overlayWindowController = OverlayWindowController { [weak self] in
            self?.stopCleaning()
            self?.onFinished()
        }
        self.overlayWindowController = overlayWindowController
        isCleaning = true
        overlayWindowController.show()
    }

    func stopCleaning() {
        guard isCleaning else {
            return
        }

        overlayWindowController?.close()
        overlayWindowController = nil
        isCleaning = false
    }
}
