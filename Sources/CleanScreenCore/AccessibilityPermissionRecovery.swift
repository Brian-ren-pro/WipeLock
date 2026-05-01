public enum AccessibilityPermissionRecoveryAction: Equatable {
    case waitForSystemUpdate
    case finish
    case relaunch
}

public struct AccessibilityPermissionRecovery: Equatable {
    public let relaunchAttemptThreshold: Int

    public init(relaunchAttemptThreshold: Int = 8) {
        self.relaunchAttemptThreshold = relaunchAttemptThreshold
    }

    public func nextAction(
        didOpenSettings: Bool,
        isTrusted: Bool,
        refreshAttempts: Int,
        canRelaunch: Bool
    ) -> AccessibilityPermissionRecoveryAction {
        guard didOpenSettings else {
            return .finish
        }

        if isTrusted {
            return .finish
        }

        guard refreshAttempts >= relaunchAttemptThreshold else {
            return .waitForSystemUpdate
        }

        return canRelaunch ? .relaunch : .finish
    }
}
