# Simple Pomodoro

A simple Pomodoro timer for the macOS menu bar. When a session ends you get a popup and a sound. The color scheme is red, white and black.

See [PRD.md](PRD.md) for the full requirements.

## Features

- Live `MM:SS` countdown in the menu bar; no Dock icon
- Focus (25 min), short break (5 min), and long break (15 min after 4 sessions)
- Start, pause, resume, reset, and skip
- Floating alert popup (Start next / Snooze 1 min / Dismiss) plus a sound when a session ends
- Settings for durations, auto-start, sound choice/mute, and launch at login
- Timer uses an absolute end time, so it stays accurate across sleep/wake

## Requirements

- Apple silicon Mac (arm64 only; no Intel/Rosetta)
- macOS 13+
- Swift 5.9+ toolchain (Xcode or Command Line Tools)

## Build and run

```bash
./build.sh
open build/Pomodoro.app
```

To install, copy `build/Pomodoro.app` to `/Applications`. The app is ad-hoc signed; if macOS blocks it, right-click it, choose Open, and confirm.

Clicking the app again (or launching it) opens the popover. Use **Quit** in the popover to exit.

## Project layout

| Path | Purpose |
|------|---------|
| `Sources/Pomodoro/TimerEngine.swift` | Timer state machine and phase logic |
| `Sources/Pomodoro/AppDelegate.swift` | Menu bar item and popover |
| `Sources/Pomodoro/AlertPanel.swift` | Floating end-of-session popup |
| `Sources/Pomodoro/Views.swift` | Popover and settings UI, sound playback |
| `Sources/Pomodoro/Settings.swift` | Persisted settings |
| `Sources/Pomodoro/Theme.swift` | Red/white/black palette and button styles |
| `build.sh` | Builds and bundles `Pomodoro.app` |

## Notes

- Sounds are the macOS system sounds Glass, Hero and Ping, copied into the app bundle at build time.
- The "Completed today" counter resets when the app quits.
