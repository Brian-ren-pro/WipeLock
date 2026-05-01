public struct MenuBarMenuItemState: Equatable {
    public let title: String
    public let isEnabled: Bool

    public init(title: String, isEnabled: Bool) {
        self.title = title
        self.isEnabled = isEnabled
    }
}

public struct MenuBarState: Equatable {
    public let isCleaningActive: Bool
    public let isAccessibilityTrusted: Bool

    public init(isCleaningActive: Bool, isAccessibilityTrusted: Bool) {
        self.isCleaningActive = isCleaningActive
        self.isAccessibilityTrusted = isAccessibilityTrusted
    }

    public var startCleaningItem: MenuBarMenuItemState {
        if isCleaningActive {
            return MenuBarMenuItemState(title: "清洁模式已启动", isEnabled: false)
        }

        if !isAccessibilityTrusted {
            return MenuBarMenuItemState(
                title: "授予辅助功能权限...",
                isEnabled: true
            )
        }

        return MenuBarMenuItemState(title: "开始清洁", isEnabled: true)
    }
}
