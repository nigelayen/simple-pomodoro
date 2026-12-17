import SwiftUI
import AppKit

// @State needs a macro plugin that Command Line Tools don't ship, so use an object.
final class ViewFlags: ObservableObject {
    @Published var showSettings = false
}

struct PopoverView: View {
    @ObservedObject var engine: TimerEngine
    @ObservedObject var settings: Settings
    @StateObject private var flags = ViewFlags()
    private var showSettings: Bool {
        get { flags.showSettings }
        nonmutating set { flags.showSettings = newValue }
    }

    private var accent: Color { engine.phase.isBreak ? Theme.white : Theme.red }

    var body: some View {
        VStack(spacing: 14) {
            if showSettings {
                SettingsView(settings: settings, done: { showSettings = false })
            } else {
                timerBody
            }
        }
        .padding(18)
        .frame(width: 280)
        .background(Theme.black)
        .preferredColorScheme(.dark)
    }

    private var timerBody: some View {
        VStack(spacing: 14) {
            Text(engine.isSnoozing ? "Snoozed" : engine.phase.label.uppercased())
                .font(.system(size: 12, weight: .bold))
                .tracking(1.5)
                .foregroundColor(accent)
                .accessibilityLabel("Current phase: \(engine.phase.label)")

            ZStack {
                Circle().stroke(Theme.white.opacity(0.15), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: engine.progress)
                    .stroke(accent, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(formatTime(engine.remaining))
                    .font(.system(size: 40, weight: .semibold).monospacedDigit())
                    .foregroundColor(Theme.white)
                    .accessibilityLabel("Time remaining \(formatTime(engine.remaining))")
            }
            .frame(width: 400 / 2.4, height: 400 / 2.4)

            Button(primaryTitle) { engine.toggle() }
                .buttonStyle(PrimaryButtonStyle())
                .keyboardShortcut(.space, modifiers: [])

            HStack(spacing: 8) {
                Button("Reset") { engine.reset() }.buttonStyle(OutlineButtonStyle())
                Button("Skip") { engine.skip() }.buttonStyle(OutlineButtonStyle())
            }

            Text("Completed today: \(engine.completedFocus)")
                .font(.system(size: 11))
                .foregroundColor(Theme.white.opacity(0.6))

            HStack {
                Button("Settings") { showSettings = true }
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
            }
            .buttonStyle(.plain)
            .font(.system(size: 12))
            .foregroundColor(Theme.white.opacity(0.75))
        }
    }

    private var primaryTitle: String {
        switch engine.state {
        case .idle: return "Start"
        case .running: return "Pause"
        case .paused: return "Resume"
        }
    }
}

struct SettingsView: View {
    @ObservedObject var settings: Settings
    var done: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("SETTINGS")
                .font(.system(size: 12, weight: .bold)).tracking(1.5)
                .foregroundColor(Theme.red)

            stepper("Focus (min)", $settings.focusMinutes, 1...120)
            stepper("Short break (min)", $settings.shortBreakMinutes, 1...120)
            stepper("Long break (min)", $settings.longBreakMinutes, 1...120)
            stepper("Sessions before long break", $settings.sessionsBeforeLongBreak, 2...8)

            Toggle("Auto-start next session", isOn: $settings.autoStartNext)
            Toggle("Play sound", isOn: $settings.soundEnabled)
            if settings.soundEnabled {
                HStack {
                    Picker("Sound", selection: $settings.soundName) {
                        ForEach(Settings.sounds, id: \.self) { Text($0).tag($0) }
                    }
                    .labelsHidden()
                    Button("Test") { SoundPlayer.play(settings.soundName) }
                        .buttonStyle(OutlineButtonStyle())
                }
            }
            Toggle("Launch at login", isOn: $settings.launchAtLogin)

            Button("Done", action: done)
                .buttonStyle(PrimaryButtonStyle())
                .frame(maxWidth: .infinity)
        }
        .toggleStyle(.switch)
        .tint(Theme.red)
        .font(.system(size: 12))
        .foregroundColor(Theme.white)
    }

    private func stepper(_ title: String, _ value: Binding<Int>, _ range: ClosedRange<Int>) -> some View {
        Stepper(value: value, in: range) {
            HStack {
                Text(title)
                Spacer()
                Text("\(value.wrappedValue)").monospacedDigit().foregroundColor(Theme.red)
            }
        }
    }
}

enum SoundPlayer {
    private static var current: NSSound?

    static func play(_ name: String) {
        let bundled = Bundle.main.url(forResource: name, withExtension: "aiff")
        let sound = bundled.flatMap { NSSound(contentsOf: $0, byReference: true) } ?? NSSound(named: name)
        current = sound
        sound?.play()
    }
}
