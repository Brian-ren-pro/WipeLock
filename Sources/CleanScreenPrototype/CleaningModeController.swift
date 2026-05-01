import AppKit
import WipeLockCore

@MainActor
final class CleaningModeController {
    private let onFinished: () -> Void
    private let keyboardInterceptor: KeyboardInterceptor
    private let safetyTimeout: TimeInterval
    private var overlayWindowController: OverlayWindowController?
    private var safetyTimer: Timer?
    private var isCleaning = false
    private var onStateChanged: (() -> Void)?

    var isCleaningActive: Bool {
        isCleaning
    }

    init(
        keyboardInterceptor: KeyboardInterceptor = KeyboardInterceptor(),
        safetyTimeout: TimeInterval = CleaningModeTiming.safetyTimeout,
        onStateChanged: (() -> Void)? = nil,
        onFinished: @escaping () -> Void
    ) {
        self.keyboardInterceptor = keyboardInterceptor
        self.safetyTimeout = safetyTimeout
        self.onStateChanged = onStateChanged
        self.onFinished = onFinished
    }

    func setOnStateChanged(_ onStateChanged: @escaping () -> Void) {
        self.onStateChanged = onStateChanged
    }

    func startCleaning() throws {
        guard !isCleaning else {
            return
        }

        let overlayWindowController = OverlayWindowController { [weak self] in
            self?.finishCleaning()
        }
        self.overlayWindowController = overlayWindowController

        do {
            try keyboardInterceptor.start()
        } catch {
            self.overlayWindowController = nil
            throw error
        }

        isCleaning = true
        overlayWindowController.show()
        startSafetyTimer()
        onStateChanged?()
    }

    func stopCleaning() {
        guard isCleaning else {
            return
        }

        stopSafetyTimer()
        keyboardInterceptor.stop()
        overlayWindowController?.close()
        overlayWindowController = nil
        isCleaning = false
        onStateChanged?()
    }

    private func finishCleaning() {
        let shouldFinish = isCleaning
        stopCleaning()

        if shouldFinish {
            onFinished()
        }
    }

    private func startSafetyTimer() {
        stopSafetyTimer()

        let timer = Timer(timeInterval: safetyTimeout, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                self?.finishCleaning()
            }
        }
        safetyTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func stopSafetyTimer() {
        safetyTimer?.invalidate()
        safetyTimer = nil
    }
}
