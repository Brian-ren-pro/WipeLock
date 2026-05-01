import AppKit

@MainActor
final class OverlayWindowController {
    private let window: NSWindow
    private let ringView: UnlockRingView

    init(onUnlock: @escaping () -> Void) {
        let screen = NSScreen.main ?? NSScreen.screens.first
        let frame = screen?.frame ?? NSRect(x: 0, y: 0, width: 1280, height: 800)

        window = NSWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false,
            screen: screen
        )
        window.backgroundColor = .black
        window.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary,
            .ignoresCycle
        ]
        window.isReleasedWhenClosed = false
        window.level = .screenSaver
        window.ignoresMouseEvents = false
        window.isOpaque = true

        ringView = UnlockRingView(frame: NSRect(origin: .zero, size: frame.size))
        ringView.autoresizingMask = [.width, .height]
        ringView.onUnlock = onUnlock
        window.contentView = ringView
    }

    func show() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func close() {
        window.orderOut(nil)
        window.close()
    }
}
