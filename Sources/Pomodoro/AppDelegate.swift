import SwiftUI
import AppKit
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings = Settings()
    private lazy var engine = TimerEngine(settings: settings)
    private let alert = AlertController()
    private var statusItem: NSStatusItem!
    private let popover = NSPopover()
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.target = self
            button.action = #selector(togglePopover(_:))
            button.imagePosition = .imageLeading
        }

        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: PopoverView(engine: engine, settings: settings)
        )

        engine.onFinish = { [weak self] info in
            guard let self else { return }
            if self.settings.soundEnabled { SoundPlayer.play(self.settings.soundName) }
            self.alert.show(info, start: { self.engine.start() }, snooze: { self.engine.snooze() })
        }

        engine.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateStatusItem() }
            .store(in: &cancellables)
        updateStatusItem()

        // Menu bar apps have no window, so open the popover to confirm launch.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in self?.showPopover() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showPopover()
        return true
    }

    private func showPopover() {
        guard let button = statusItem.button, !popover.isShown else { return }
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }

    @objc private func togglePopover(_ sender: Any?) {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func updateStatusItem() {
        guard let button = statusItem.button else { return }
        let symbol = engine.phase.isBreak ? "cup.and.saucer.fill" : "timer"
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Pomodoro")
        image?.isTemplate = engine.state == .idle
        button.image = image
        button.contentTintColor = engine.state == .idle ? nil : (engine.phase.isBreak ? nil : Theme.nsRed)

        if engine.state == .idle {
            button.title = ""
        } else {
            button.attributedTitle = NSAttributedString(
                string: " " + formatTime(engine.remaining),
                attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .medium)]
            )
        }
    }
}
