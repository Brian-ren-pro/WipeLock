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
            contentRect: NSRect(x: 0, y: 0, width: 860, height: 560),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "WipeLock"
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: 760, height: 500)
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
            VisualEffectView(material: .sidebar, blendingMode: .behindWindow)
                .ignoresSafeArea()

            HStack(spacing: 0) {
                previewPane
                    .frame(minWidth: 360)

                Divider()
                    .overlay(Color.black.opacity(0.08))

                controlPane
                    .frame(width: 360)
            }
            .padding(24)
        }
        .frame(minWidth: 760, minHeight: 500)
    }

    private var previewPane: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("WipeLock")
                    .font(.system(size: 34, weight: .semibold, design: .rounded))
                Text("A quiet lock screen for cleaning your Mac.")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(.secondary)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.black)
                    .shadow(color: .black.opacity(0.22), radius: 24, x: 0, y: 16)

                VStack(spacing: 18) {
                    UnlockPreviewRing()
                        .frame(width: 104, height: 104)

                    Text("Hold the ring for five seconds to unlock.")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.52))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Text("Keyboard input is blocked only while cleaning mode is active. Pointer input stays available for the unlock ring.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.trailing, 24)
    }

    private var controlPane: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                StatusPill(
                    title: isAccessibilityTrusted ? "Ready" : "Permission Needed",
                    systemImage: isAccessibilityTrusted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill",
                    color: isAccessibilityTrusted ? .green : .orange
                )
                Spacer()
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Clean safely")
                    .font(.system(size: 24, weight: .semibold))
                Text("Start a black-screen cleaning session. WipeLock keeps the keyboard quiet until you complete the ring hold.")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 10) {
                Button(action: onStartCleaning) {
                    Label(
                        isCleaningActive ? "Cleaning..." : "Start Cleaning",
                        systemImage: "play.fill"
                    )
                    .frame(maxWidth: .infinity)
                }
                .controlSize(.large)
                .buttonStyle(.borderedProminent)
                .disabled(isCleaningActive)

                Button(action: onGrantAccess) {
                    Label("Open Accessibility Settings", systemImage: "lock.shield")
                        .frame(maxWidth: .infinity)
                }
                .controlSize(.large)
                .buttonStyle(.bordered)
            }

            VStack(alignment: .leading, spacing: 12) {
                ReadinessRow(
                    systemImage: "keyboard",
                    title: "Keyboard lock",
                    detail: "Blocks key presses during cleaning mode."
                )
                ReadinessRow(
                    systemImage: "cursorarrow.click.2",
                    title: "Ring unlock",
                    detail: "Trackpad and mouse stay available for the five-second hold."
                )
                ReadinessRow(
                    systemImage: "timer",
                    title: "Safety timeout",
                    detail: "Development builds exit after 120 seconds."
                )
            }
            .padding(.top, 4)

            Spacer()

            Text("First GitHub builds may require right-click Open because they are not notarized yet.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.leading, 24)
    }
}

private struct UnlockPreviewRing: View {
    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.28), lineWidth: 2)
            Circle()
                .trim(from: 0, to: 0.68)
                .stroke(
                    .white,
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
        .padding(16)
    }
}

private struct StatusPill: View {
    let title: String
    let systemImage: String
    let color: Color

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.12), in: Capsule())
    }
}

private struct ReadinessRow: View {
    let systemImage: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 22, height: 22)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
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
