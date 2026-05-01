import AppKit
import SwiftUI
import WipeLockCore

@MainActor
final class MainWindowController {
    private let cleaningModeController: CleaningModeController
    private let onStartCleaning: () -> Void
    private let onGrantAccess: () -> Void
    private let window: NSWindow

    init(
        cleaningModeController: CleaningModeController,
        onStartCleaning: @escaping () -> Void,
        onGrantAccess: @escaping () -> Void
    ) {
        self.cleaningModeController = cleaningModeController
        self.onStartCleaning = onStartCleaning
        self.onGrantAccess = onGrantAccess

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 560, height: 420),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "WipeLock"
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: 520, height: 380)
        window.center()
        refresh()
    }

    func show() {
        refresh()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func refresh() {
        window.contentView = NSHostingView(
            rootView: WipeLockDashboardView(
                isAccessibilityTrusted: KeyboardInterceptor.isAccessibilityTrusted(prompt: false),
                isCleaningActive: cleaningModeController.isCleaningActive,
                onStartCleaning: onStartCleaning,
                onGrantAccess: onGrantAccess
            )
        )
    }
}

private struct WipeLockDashboardView: View {
    let isAccessibilityTrusted: Bool
    let isCleaningActive: Bool
    let onStartCleaning: () -> Void
    let onGrantAccess: () -> Void

    var body: some View {
        ZStack {
            Color(nsColor: .windowBackgroundColor)
                .ignoresSafeArea()

            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(.white.opacity(0.28))
                .blur(radius: 34)
                .frame(width: 320, height: 220)
                .offset(y: -18)
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer(minLength: 30)
                centerAction
                Spacer(minLength: 24)
                footer
            }
            .padding(.horizontal, 34)
            .padding(.top, 34)
            .padding(.bottom, 26)
        }
        .frame(minWidth: 520, minHeight: 380)
    }

    private var centerAction: some View {
        VStack(spacing: 18) {
            Button(action: onStartCleaning) {
                StartCleanRing(isCleaningActive: isCleaningActive)
                    .frame(width: 156, height: 156)
                    .padding(8)
                    .contentShape(Circle())
            }
            .accessibilityLabel(isCleaningActive ? "清洁模式已启动" : "开始清洁")
            .buttonStyle(.plain)
            .disabled(isCleaningActive)

            Text(isCleaningActive ? "清洁模式已启动" : "清洁你的 Mac")
                .font(.system(size: 19, weight: .medium, design: .rounded))
                .foregroundStyle(.primary.opacity(0.82))
        }
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Button(action: onGrantAccess) {
                Text(permissionLine)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary.opacity(isAccessibilityTrusted ? 0.74 : 0.9))
            }
            .buttonStyle(.plain)
        }
    }

    private var permissionLine: String {
        isAccessibilityTrusted
            ? "已获得辅助功能权限"
            : "辅助功能未授权，点击前往系统设置"
    }
}

private struct StartCleanRing: View {
    let isCleaningActive: Bool
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.08), radius: 24, x: 0, y: 14)

            Circle()
                .stroke(Color.primary.opacity(0.18), lineWidth: 1)
                .padding(1)

            Circle()
                .trim(from: 0, to: 0.74)
                .stroke(
                    Color.primary.opacity(0.72),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round)
                )
                .rotationEffect(.degrees(isAnimating ? 270 : -90))
                .animation(
                    .linear(duration: CleaningModeTiming.unlockHoldDuration).repeatForever(autoreverses: false),
                    value: isAnimating
                )
                .padding(34)

            VStack(spacing: 2) {
                Text(isCleaningActive ? "清洁中" : "开始")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary.opacity(isCleaningActive ? 0.48 : 0.84))

                Text(isCleaningActive ? "已锁定" : "点击")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary.opacity(0.7))
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}
