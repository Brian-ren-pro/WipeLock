import Foundation

public struct UnlockHoldSnapshot: Equatable {
    public let progress: Double
    public let isComplete: Bool

    public init(progress: Double, isComplete: Bool) {
        self.progress = progress
        self.isComplete = isComplete
    }
}

public struct UnlockHoldTracker {
    public let requiredDuration: TimeInterval
    private var holdStart: TimeInterval?

    public init(requiredDuration: TimeInterval) {
        self.requiredDuration = requiredDuration
    }

    public mutating func begin(at time: TimeInterval) {
        holdStart = time
    }

    public mutating func update(at time: TimeInterval, isInsideTarget: Bool) -> UnlockHoldSnapshot {
        if !isInsideTarget {
            cancel()
            return UnlockHoldSnapshot(progress: 0, isComplete: false)
        }

        return snapshot(at: time, isInsideTarget: isInsideTarget)
    }

    public mutating func cancel() {
        holdStart = nil
    }

    public func snapshot(at time: TimeInterval, isInsideTarget: Bool) -> UnlockHoldSnapshot {
        guard isInsideTarget, let holdStart else {
            return UnlockHoldSnapshot(progress: 0, isComplete: false)
        }

        let elapsed = max(0, time - holdStart)
        let progress = min(1, elapsed / requiredDuration)
        return UnlockHoldSnapshot(progress: progress, isComplete: progress >= 1)
    }
}
