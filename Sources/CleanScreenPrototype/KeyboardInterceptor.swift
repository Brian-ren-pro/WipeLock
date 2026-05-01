import ApplicationServices
import CleanScreenCore
import CoreGraphics
import Foundation

private let accessibilityPromptOptionKey = "AXTrustedCheckOptionPrompt"
private let systemDefinedCGEventType = CGEventType(rawValue: 14)!

enum KeyboardInterceptorError: Error, LocalizedError {
    case accessibilityPermissionMissing
    case eventTapCreationFailed

    var errorDescription: String? {
        switch self {
        case .accessibilityPermissionMissing:
            return "Accessibility permission is required to block keyboard input."
        case .eventTapCreationFailed:
            return "The keyboard event tap could not be created."
        }
    }
}

final class KeyboardInterceptor {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var suppressedEventCount = 0

    deinit {
        stop()
    }

    static func isAccessibilityTrusted(prompt: Bool) -> Bool {
        let options = [
            accessibilityPromptOptionKey: prompt
        ] as CFDictionary

        return AXIsProcessTrustedWithOptions(options)
    }

    func start() throws {
        guard eventTap == nil else {
            return
        }

        guard Self.isAccessibilityTrusted(prompt: false) else {
            throw KeyboardInterceptorError.accessibilityPermissionMissing
        }

        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: Self.eventsOfInterest,
            callback: Self.eventTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            throw KeyboardInterceptorError.eventTapCreationFailed
        }

        guard let runLoopSource = CFMachPortCreateRunLoopSource(
            kCFAllocatorDefault,
            eventTap,
            0
        ) else {
            CFMachPortInvalidate(eventTap)
            throw KeyboardInterceptorError.eventTapCreationFailed
        }

        self.eventTap = eventTap
        self.runLoopSource = runLoopSource

        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)
        suppressedEventCount = 0
        print("CleanScreenPrototype: keyboard interceptor started")
    }

    func stop() {
        if eventTap != nil {
            print("CleanScreenPrototype: keyboard interceptor stopped; suppressed keyboard events: \(suppressedEventCount)")
        }

        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }

        if let eventTap {
            CFMachPortInvalidate(eventTap)
        }

        runLoopSource = nil
        eventTap = nil
    }

    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        guard let category = CleaningInputEventCategory(cgEventType: type) else {
            return Unmanaged.passUnretained(event)
        }

        if KeyboardEventPolicy.shouldSuppress(category) {
            suppressedEventCount += 1
            return nil
        }

        return Unmanaged.passUnretained(event)
    }

    private static let eventTapCallback: CGEventTapCallBack = { _, type, event, userInfo in
        guard let userInfo else {
            return Unmanaged.passUnretained(event)
        }

        let interceptor = Unmanaged<KeyboardInterceptor>
            .fromOpaque(userInfo)
            .takeUnretainedValue()

        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let eventTap = interceptor.eventTap {
                CGEvent.tapEnable(tap: eventTap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }

        return interceptor.handle(type: type, event: event)
    }

    private static let eventsOfInterest: CGEventMask = {
        let eventTypes: [CGEventType] = [
            .keyDown,
            .keyUp,
            .flagsChanged,
            systemDefinedCGEventType
        ]

        return eventTypes.reduce(CGEventMask(0)) { result, eventType in
            result | (CGEventMask(1) << eventType.rawValue)
        }
    }()
}

private extension CleaningInputEventCategory {
    init?(cgEventType: CGEventType) {
        if cgEventType == systemDefinedCGEventType {
            self = .systemDefinedKeyboard
            return
        }

        switch cgEventType {
        case .keyDown:
            self = .keyDown
        case .keyUp:
            self = .keyUp
        case .flagsChanged:
            self = .flagsChanged
        case .leftMouseDown:
            self = .leftMouseDown
        case .leftMouseUp:
            self = .leftMouseUp
        case .mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged:
            self = .mouseMoved
        case .scrollWheel:
            self = .scrollWheel
        default:
            self = .other
        }
    }
}
