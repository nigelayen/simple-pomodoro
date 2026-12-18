# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A macOS menu bar Pomodoro timer (Swift 5.9, macOS 13+, SwiftUI + AppKit). Single SwiftPM executable target, no dependencies, no tests, no linter. Requirements live in `PRD.md`.

## Commands

```bash
./build.sh                  # release build + assemble build/Pomodoro.app
open build/Pomodoro.app     # run it
swift build                 # quick compile check (no bundle)
```

`swift run` is not a good way to test: the app needs the bundle (`LSUIElement`, system sounds copied into `Contents/Resources`, `SMAppService` launch-at-login). `build.sh` writes `Info.plist` inline, copies Glass/Hero/Ping from `/System/Library/Sounds`, and ad-hoc signs the app. Change bundle metadata there, not in a plist file.

## Architecture

- `main.swift` creates `NSApplication` manually and installs `AppDelegate`. There is no SwiftUI `App`/scene; the app is an `.accessory` agent with no windows.
- `AppDelegate` owns the three long-lived objects (`Settings`, `TimerEngine`, `AlertPanel`/alert controller) and wires them together:
  - `engine.onFinish` plays the sound and shows the floating alert. The engine never touches UI itself.
  - `engine.objectWillChange` drives the menu bar title/icon (`updateStatusItem`).
  - The popover hosts SwiftUI (`Views.swift`) through `NSHostingController`.
- `TimerEngine` is the state machine (`Phase` focus/shortBreak/longBreak × `RunState` idle/running/paused). Non-obvious points:
  - Time is computed from an absolute `endDate`, polled by a 0.25s ticker and re-checked on `NSWorkspace.didWakeNotification`, so sleep/wake and drift are harmless. Don't replace this with tick counting.
  - Snooze is a 60s run flagged by `isSnoozing`; when it finishes it re-emits `lastAlert` and does not advance the phase.
  - The phase is advanced when a session finishes (or is skipped), not when the next one starts. After `finish()` the engine is `.idle` with `remaining` already set for the upcoming phase.
  - `Settings.objectWillChange` re-syncs `remaining` while idle so edited durations show immediately.
- `Settings` is `UserDefaults`-backed: each `@Published` property writes through in `didSet`, with defaults applied in `init`. `launchAtLogin` also registers/unregisters via `SMAppService`.
- "Completed today" (`completedFocus`) is in-memory only and resets on quit, by design.

The source list in the README may lag behind the code; check `Sources/Pomodoro/` for the actual files.
