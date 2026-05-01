public enum DockReopenAction: Equatable {
    case letSystemHandle
    case showMainWindow
}

public struct DockReopenPolicy: Equatable {
    public init() {}

    public func action(hasVisibleWindows: Bool) -> DockReopenAction {
        hasVisibleWindows ? .letSystemHandle : .showMainWindow
    }
}
