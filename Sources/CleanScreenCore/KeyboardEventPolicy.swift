public enum CleaningInputEventCategory: Equatable {
    case keyDown
    case keyUp
    case flagsChanged
    case systemDefinedKeyboard
    case leftMouseDown
    case leftMouseUp
    case mouseMoved
    case scrollWheel
    case other
}

public enum KeyboardEventPolicy {
    public static func shouldSuppress(_ category: CleaningInputEventCategory) -> Bool {
        switch category {
        case .keyDown, .keyUp, .flagsChanged, .systemDefinedKeyboard:
            return true
        case .leftMouseDown, .leftMouseUp, .mouseMoved, .scrollWheel, .other:
            return false
        }
    }
}
