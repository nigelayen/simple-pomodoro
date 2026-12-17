import SwiftUI
import AppKit

private final class AlertPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

struct AlertView: View {
    let info: AlertInfo
    let onStart: () -> Void
    let onSnooze: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "timer")
                .font(.system(size: 34, weight: .semibold))
                .foregroundColor(Theme.red)
            Text(info.title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.black)
            Text(info.message)
                .font(.system(size: 14))
                .foregroundColor(Theme.black.opacity(0.8))
                .multilineTextAlignment(.center)
            HStack(spacing: 8) {
                Button(info.nextActionTitle, action: onStart)
                    .buttonStyle(PrimaryButtonStyle())
                    .keyboardShortcut(.defaultAction)
                Button("Snooze 1 min", action: onSnooze)
                    .buttonStyle(OutlineButtonStyle(color: Theme.black))
                Button("Dismiss", action: onDismiss)
                    .buttonStyle(OutlineButtonStyle(color: Theme.black))
            }
        }
        .padding(24)
        .frame(width: 400)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.white))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.black, lineWidth: 2))
        .environment(\.colorScheme, .light)
    }
}

final class AlertController {
    private var panel: NSPanel?

    func show(_ info: AlertInfo, start: @escaping () -> Void, snooze: @escaping () -> Void) {
        close()

        let view = AlertView(
            info: info,
            onStart: { [weak self] in self?.close(); start() },
            onSnooze: { [weak self] in self?.close(); snooze() },
            onDismiss: { [weak self] in self?.close() }
        )
        let host = NSHostingView(rootView: view)
        let size = host.fittingSize

        let p = AlertPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        p.contentView = host
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        p.level = .floating
        p.isReleasedWhenClosed = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        // Show on the display the user is currently working on.
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
        if let f = screen?.visibleFrame {
            p.setFrameOrigin(NSPoint(x: f.midX - size.width / 2, y: f.midY - size.height / 2 + 80))
        }

        panel = p
        p.orderFrontRegardless()
        p.makeKey()
    }

    func close() {
        panel?.orderOut(nil)
        panel = nil
    }
}
