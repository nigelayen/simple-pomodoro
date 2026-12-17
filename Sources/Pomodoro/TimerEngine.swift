import Foundation
import AppKit
import Combine

enum Phase {
    case focus, shortBreak, longBreak

    var label: String {
        switch self {
        case .focus: return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }
    var isBreak: Bool { self != .focus }
}

enum RunState { case idle, running, paused }

struct AlertInfo {
    let title: String
    let message: String
    let nextActionTitle: String
}

final class TimerEngine: ObservableObject {
    @Published private(set) var phase: Phase = .focus
    @Published private(set) var state: RunState = .idle
    @Published private(set) var remaining: TimeInterval
    @Published private(set) var completedFocus = 0
    @Published private(set) var isSnoozing = false

    var onFinish: ((AlertInfo) -> Void)?

    private let settings: Settings
    private var endDate: Date?
    private var ticker: Timer?
    private var lastAlert: AlertInfo?
    private var settingsObserver: AnyCancellable?
    private var wakeObserver: NSObjectProtocol?

    init(settings: Settings) {
        self.settings = settings
        remaining = TimeInterval(settings.focusMinutes * 60)

        // Keep the idle countdown in sync with edited durations.
        settingsObserver = settings.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.syncIdleRemaining() }

        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.tick() }
    }

    var progress: Double {
        let total = isSnoozing ? 60 : duration(for: phase)
        guard total > 0 else { return 0 }
        return max(0, min(1, 1 - remaining / total))
    }

    func duration(for phase: Phase) -> TimeInterval {
        switch phase {
        case .focus: return TimeInterval(settings.focusMinutes * 60)
        case .shortBreak: return TimeInterval(settings.shortBreakMinutes * 60)
        case .longBreak: return TimeInterval(settings.longBreakMinutes * 60)
        }
    }

    // MARK: Controls

    func start() {
        guard state != .running else { return }
        if state == .idle { remaining = isSnoozing ? 60 : duration(for: phase) }
        endDate = Date().addingTimeInterval(remaining)
        state = .running
        startTicker()
    }

    func pause() {
        guard state == .running else { return }
        tick()
        guard state == .running else { return }
        stopTicker()
        state = .paused
    }

    func toggle() {
        state == .running ? pause() : start()
    }

    func reset() {
        stopTicker()
        isSnoozing = false
        state = .idle
        endDate = nil
        remaining = duration(for: phase)
    }

    func skip() {
        stopTicker()
        isSnoozing = false
        if phase == .focus { completedFocus += 1 }
        advance()
        state = .idle
        endDate = nil
        remaining = duration(for: phase)
    }

    func snooze() {
        stopTicker()
        isSnoozing = true
        state = .idle
        remaining = 60
        start()
    }

    // MARK: Internals

    private func syncIdleRemaining() {
        if state == .idle && !isSnoozing { remaining = duration(for: phase) }
    }

    private func startTicker() {
        stopTicker()
        let t = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        ticker = t
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    // Based on an absolute end date so sleep/wake and timer drift are harmless.
    private func tick() {
        guard state == .running, let end = endDate else { return }
        let left = end.timeIntervalSinceNow
        if left <= 0 {
            finish()
        } else {
            remaining = left
        }
    }

    private func advance() {
        if phase == .focus {
            let n = max(2, settings.sessionsBeforeLongBreak)
            phase = (completedFocus % n == 0 && completedFocus > 0) ? .longBreak : .shortBreak
        } else {
            phase = .focus
        }
    }

    private func finish() {
        stopTicker()
        endDate = nil
        remaining = 0

        let info: AlertInfo
        if isSnoozing, let last = lastAlert {
            isSnoozing = false
            info = last
        } else {
            let finished = phase
            if finished == .focus { completedFocus += 1 }
            advance()
            switch (finished, phase) {
            case (.focus, .longBreak):
                info = AlertInfo(title: "Focus complete",
                                 message: "Great work! Take a \(settings.longBreakMinutes) min long break.",
                                 nextActionTitle: "Start Break")
            case (.focus, _):
                info = AlertInfo(title: "Focus complete",
                                 message: "Take a \(settings.shortBreakMinutes) min break.",
                                 nextActionTitle: "Start Break")
            default:
                info = AlertInfo(title: "Break over",
                                 message: "Time to focus for \(settings.focusMinutes) min.",
                                 nextActionTitle: "Start Focus")
            }
            lastAlert = info
        }

        state = .idle
        remaining = duration(for: phase)
        onFinish?(info)
        if settings.autoStartNext && !isSnoozing { start() }
    }
}

func formatTime(_ t: TimeInterval) -> String {
    let s = Int(ceil(max(0, t)))
    return String(format: "%02d:%02d", s / 60, s % 60)
}
