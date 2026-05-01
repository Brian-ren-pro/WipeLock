import AppKit
import SwiftUI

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
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                Spacer(minLength: 18)
                centerAction
                Spacer(minLength: 18)
                footer
            }
            .padding(.horizontal, 34)
            .padding(.top, 28)
            .padding(.bottom, 26)
        }
        .frame(minWidth: 520, minHeight: 380)
    }

    private var header: some View {
        HStack {
            Spacer()

            InfoHoverButton(isAccessibilityTrusted: isAccessibilityTrusted)
        }
    }

    private var centerAction: some View {
        VStack(spacing: 20) {
            Button(action: onStartCleaning) {
                ZStack {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 148, height: 148)
                        .shadow(color: .black.opacity(0.16), radius: 24, x: 0, y: 16)

                    UnlockPreviewRing()
                        .frame(width: 86, height: 86)

                    Image(systemName: "play.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white.opacity(0.88))
                        .offset(x: 1)
                }
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .disabled(isCleaningActive)

            Text(isCleaningActive ? "清洁模式已启动" : "开始清洁你的 Mac")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.primary.opacity(0.88))
        }
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Button(action: onGrantAccess) {
                Text(permissionLine)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(isAccessibilityTrusted ? .secondary : Color.orange)
            }
            .buttonStyle(.plain)

            Text("首次从 GitHub 下载可能需要右键打开。")
                .font(.system(size: 11))
                .foregroundStyle(.secondary.opacity(0.72))
        }
    }

    private var permissionLine: String {
        isAccessibilityTrusted
            ? "已获得辅助功能权限，键盘锁定可用"
            : "需要辅助功能权限，点击前往系统设置"
    }
}

private struct UnlockPreviewRing: View {
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.22), lineWidth: 2)
            Circle()
                .trim(from: 0, to: 0.72)
                .stroke(
                    .white.opacity(0.92),
                    style: StrokeStyle(lineWidth: 2.4, lineCap: .round)
                )
                .rotationEffect(.degrees(isAnimating ? 270 : -90))
                .animation(.easeInOut(duration: 5).repeatForever(autoreverses: false), value: isAnimating)
        }
        .padding(14)
        .onAppear {
            isAnimating = true
        }
    }
}

private struct InfoHoverButton: View {
    let isAccessibilityTrusted: Bool
    @State private var isHovering = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: "info.circle")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 30, height: 30)
                .contentShape(Circle())
                .onHover { hovering in
                    withAnimation(.easeOut(duration: 0.16)) {
                        isHovering = hovering
                    }
                }

            if isHovering {
                VStack(alignment: .leading, spacing: 8) {
                    Text("说明")
                        .font(.system(size: 13, weight: .semibold))
                    Text("WipeLock 会在清洁模式中显示黑屏并拦截键盘输入。触控板和鼠标仍可用于长按圆环解锁。")
                    Text("权限状态：\(isAccessibilityTrusted ? "已授权" : "未授权")")
                    Text("隐私：不记录按键内容，不联网，不上传数据。")
                    Text("未公证版本首次打开可能需要右键选择“打开”。")
                }
                .font(.system(size: 11))
                .foregroundStyle(.primary.opacity(0.82))
                .lineSpacing(2)
                .padding(14)
                .frame(width: 260, alignment: .leading)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.14), radius: 18, x: 0, y: 10)
                .offset(x: 0, y: 30)
                .zIndex(10)
            }
        }
    }
}

private struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
