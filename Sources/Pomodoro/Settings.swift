import Foundation
import ServiceManagement

final class Settings: ObservableObject {
    static let sounds = ["Glass", "Hero", "Ping"]

    private let d = UserDefaults.standard

    @Published var focusMinutes: Int { didSet { d.set(focusMinutes, forKey: "focusMinutes") } }
    @Published var shortBreakMinutes: Int { didSet { d.set(shortBreakMinutes, forKey: "shortBreakMinutes") } }
    @Published var longBreakMinutes: Int { didSet { d.set(longBreakMinutes, forKey: "longBreakMinutes") } }
    @Published var sessionsBeforeLongBreak: Int { didSet { d.set(sessionsBeforeLongBreak, forKey: "sessionsBeforeLongBreak") } }
    @Published var autoStartNext: Bool { didSet { d.set(autoStartNext, forKey: "autoStartNext") } }
    @Published var soundEnabled: Bool { didSet { d.set(soundEnabled, forKey: "soundEnabled") } }
    @Published var soundName: String { didSet { d.set(soundName, forKey: "soundName") } }
    @Published var launchAtLogin: Bool {
        didSet {
            d.set(launchAtLogin, forKey: "launchAtLogin")
            if launchAtLogin { try? SMAppService.mainApp.register() }
            else { try? SMAppService.mainApp.unregister() }
        }
    }

    init() {
        let d = UserDefaults.standard
        func int(_ key: String, _ def: Int) -> Int {
            d.object(forKey: key) == nil ? def : d.integer(forKey: key)
        }
        func bool(_ key: String, _ def: Bool) -> Bool {
            d.object(forKey: key) == nil ? def : d.bool(forKey: key)
        }
        focusMinutes = int("focusMinutes", 25)
        shortBreakMinutes = int("shortBreakMinutes", 5)
        longBreakMinutes = int("longBreakMinutes", 15)
        sessionsBeforeLongBreak = int("sessionsBeforeLongBreak", 4)
        autoStartNext = bool("autoStartNext", false)
        soundEnabled = bool("soundEnabled", true)
        soundName = d.string(forKey: "soundName") ?? Settings.sounds[0]
        launchAtLogin = bool("launchAtLogin", false)
    }
}
