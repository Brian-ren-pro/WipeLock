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
            return MenuBarMenuItemState(title: "Cleaning...", isEnabled: false)
        }

        if !isAccessibilityTrusted {
            return MenuBarMenuItemState(
                title: "Grant Accessibility Permission...",
                isEnabled: true
            )
        }

        return MenuBarMenuItemState(title: "Start Cleaning", isEnabled: true)
    }
}
