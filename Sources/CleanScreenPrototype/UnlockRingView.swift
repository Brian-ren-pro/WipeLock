import AppKit
import WipeLockCore

final class UnlockRingView: NSView {
    var onUnlock: (() -> Void)?

    private let ringRadius: CGFloat = 32
    private let ringLineWidth: CGFloat = 2
    private let hitPadding: CGFloat = 18
    private var tracker = UnlockHoldTracker(requiredDuration: CleaningModeTiming.unlockHoldDuration)
    private var progress: Double = 0
    private var isHolding = false
    private var didComplete = false
    private var timer: Timer?

    override var acceptsFirstResponder: Bool {
        true
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.setFill()
        dirtyRect.fill()

        drawBaseRing()
        drawProgressRing()
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        guard ringHitRect.contains(point), !didComplete else {
            return
        }

        isHolding = true
        progress = 0
        tracker.begin(at: currentTime)
        updateHold()
        startTimer()
    }

    override func mouseDragged(with event: NSEvent) {
        updateHold()
    }

    override func mouseUp(with event: NSEvent) {
        guard !didComplete else {
            return
        }

        resetHold()
    }

    private var currentTime: TimeInterval {
        ProcessInfo.processInfo.systemUptime
    }

    private var ringCenter: NSPoint {
        NSPoint(x: bounds.midX, y: bounds.midY)
    }

    private var ringRect: NSRect {
        NSRect(
            x: ringCenter.x - ringRadius,
            y: ringCenter.y - ringRadius,
            width: ringRadius * 2,
            height: ringRadius * 2
        )
    }

    private var ringHitRect: NSRect {
        ringRect.insetBy(dx: -hitPadding, dy: -hitPadding)
    }

    private func startTimer() {
        timer?.invalidate()

        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                self?.updateHold()
            }
        }
        self.timer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func updateHold() {
        guard isHolding else {
            return
        }

        let isInsideTarget = isCurrentPointerInsideTarget()
        let snapshot = tracker.update(at: currentTime, isInsideTarget: isInsideTarget)
        progress = snapshot.progress
        needsDisplay = true

        if snapshot.isComplete {
            completeUnlock()
        } else if !isInsideTarget {
            resetHold()
        }
    }

    private func resetHold() {
        isHolding = false
        progress = 0
        tracker.cancel()
        stopTimer()
        needsDisplay = true
    }

    private func completeUnlock() {
        didComplete = true
        isHolding = false
        progress = 1
        stopTimer()
        needsDisplay = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { [weak self] in
            self?.onUnlock?()
        }
    }

    private func isCurrentPointerInsideTarget() -> Bool {
        guard let window else {
            return false
        }

        let windowPoint = window.mouseLocationOutsideOfEventStream
        let localPoint = convert(windowPoint, from: nil)
        return ringHitRect.contains(localPoint)
    }

    private func drawBaseRing() {
        let color: NSColor = didComplete ? .systemGreen : .white
        color.withAlphaComponent(didComplete ? 1 : 0.86).setStroke()

        let path = NSBezierPath(ovalIn: ringRect)
        path.lineWidth = ringLineWidth
        path.stroke()
    }

    private func drawProgressRing() {
        guard progress > 0, !didComplete else {
            return
        }

        NSColor.white.setStroke()

        let path = NSBezierPath()
        path.lineWidth = ringLineWidth + 1
        path.lineCapStyle = .round
        path.appendArc(
            withCenter: ringCenter,
            radius: ringRadius,
            startAngle: 90,
            endAngle: 90 - CGFloat(progress * 360),
            clockwise: true
        )
        path.stroke()
    }
}
