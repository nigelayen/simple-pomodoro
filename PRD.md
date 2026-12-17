# PRD: Menu Bar Pomodoro Timer

**Status:** Draft v1.0 | **Platform:** macOS | **Owner:** Nigel Ayen

## 1. Overview
A minimal Pomodoro timer that lives in the macOS menu bar. Users start a focus session with one click, see remaining time at a glance, and are alerted at the end of each session with a popup and a sound.

## 2. Goals
- Start, pause, and reset a Pomodoro in ≤ 2 clicks from the menu bar.
- Show remaining time without opening any window.
- Reliably alert the user when a session ends (popup + sound).
- Stay lightweight: no Dock icon, minimal CPU/memory.

## 3. Non-Goals (v1)
- Task lists, projects, or tagging.
- Statistics, history, or cloud sync.
- Multi-device support, accounts, or integrations.
- Windows/Linux support.

## 4. Target User
Individual knowledge workers, students, and developers who use the Pomodoro technique and want a low-friction, always-visible timer.

## 5. User Stories
1. As a user, I click the menu bar icon and start a 25-minute focus session.
2. As a user, I see the remaining time in the menu bar while the timer runs.
3. As a user, I pause, resume, or reset the timer from the dropdown.
4. As a user, I get a popup and hear a sound when a session ends, so I notice even if I'm in another app.
5. As a user, I am automatically offered a break after focus, and a focus session after a break.
6. As a user, I can adjust durations and mute the sound.

## 6. Functional Requirements

### 6.1 Timer
| ID | Requirement |
|----|-------------|
| F1 | Default durations: Focus 25 min, Short break 5 min, Long break 15 min. |
| F2 | Long break occurs after every 4 completed focus sessions (configurable). |
| F3 | Controls: Start, Pause, Resume, Reset, Skip. |
| F4 | Timer continues accurately when the Mac sleeps/wakes (based on absolute end time, not tick counting). |
| F5 | Session ends automatically; next phase is not auto-started unless "Auto-start next session" is enabled (default off). |

### 6.2 Menu Bar
| ID | Requirement |
|----|-------------|
| M1 | Menu bar item shows an icon (tomato/circle) plus remaining time `MM:SS` while running; icon only when idle. |
| M2 | Clicking opens a dropdown/popover with: current phase label, large countdown, primary action button, Reset, Skip, Settings, Quit. |
| M3 | Icon state differs by phase: Focus (red), Break (white/neutral), Idle (monochrome template). |
| M4 | App runs as a menu bar agent only (no Dock icon, no main window). |
| M5 | Optional: launch at login (setting, default off). |

### 6.3 Alerts
| ID | Requirement |
|----|-------------|
| A1 | When any session ends, display a **popup** that appears above other windows, with the message (e.g., "Focus complete — take a 5 min break") and buttons: **Start Break/Focus**, **Snooze 1 min**, **Dismiss**. |
| A2 | When any session ends, play an **alert sound** simultaneously with the popup. |
| A3 | Sound is bundled with the app, plays once, ≤ 3 seconds, and respects system volume. |
| A4 | Settings allow muting the sound and choosing from 3 bundled sounds. |
| A5 | The popup persists until the user acts on it (no auto-dismiss). It shows on the active display. |
| A6 | Popup must still appear when Do Not Disturb/Focus mode is on (in-app window, not solely a system notification). A system notification is a fallback if permitted. |

### 6.4 Settings
- Focus / short break / long break durations (1–120 min).
- Sessions before long break (2–8).
- Auto-start next session (toggle).
- Sound on/off and sound choice.
- Launch at login (toggle).
- Settings persist across launches (UserDefaults).

## 7. Design

### 7.1 Color Scheme
| Role | Color | Hex |
|------|-------|-----|
| Primary / accent (Focus, primary buttons, progress) | Red | `#D32F2F` |
| Background / surfaces (light areas, text on dark) | White | `#FFFFFF` |
| Text, dark surfaces, secondary elements | Black | `#111111` |

Guidance:
- Popover: black background, white countdown text, red primary button and progress ring.
- Alert popup: white card with black text, red primary button, black secondary buttons.
- Break phase: white progress ring on black to distinguish from red focus.
- Maintain WCAG AA contrast (≥ 4.5:1) for all text. No colors outside this palette other than tints/opacity of these three.

### 7.2 Layout & Style
- Clean, minimal, rounded corners, system font (SF Pro), large tabular-figure countdown.
- Menu bar icon supports light and dark menu bars.

## 8. Non-Functional Requirements
- **Performance:** < 1% CPU idle, < 50 MB memory, < 1 s launch.
- **Accuracy:** Timer drift < 1 s per session.
- **Reliability:** Alert fires 100% of the time a session completes, including after sleep/wake.
- **Privacy:** No network access, no analytics, all data local.
- **Compatibility:** macOS 13+, Apple Silicon.
- **Accessibility:** VoiceOver labels on all controls; keyboard operable; popup is announced.

## 9. Technical Approach (suggested)
- Swift + SwiftUI, `MenuBarExtra` (or `NSStatusItem` + `NSPopover`).
- Timer based on stored end `Date`, refreshed via a 1 s `Timer`; recompute on wake (`NSWorkspace.didWakeNotification`).
- Alert popup: floating `NSPanel` (level `.floating`) shown on all Spaces; sound via `NSSound`/`AVAudioPlayer`.
- Settings via `@AppStorage`; launch at login via `SMAppService`.
- Set `LSUIElement = YES` to hide Dock icon.

## 10. Success Metrics
- Start-to-running in ≤ 2 clicks.
- Zero missed alerts in QA across sleep/wake, DND, and full-screen app scenarios.
- Idle resource usage within targets in Activity Monitor.
- Personal/adoption: used daily for 2 consecutive weeks.

## 11. Acceptance Criteria
1. Launching the app adds a menu bar item and no Dock icon.
2. Starting a 25-min focus shows a live countdown in the menu bar.
3. Pause/resume/reset behave correctly and preserve remaining time.
4. At 00:00, a popup and a sound occur together, and the popup stays until dismissed.
5. Closing the lid mid-session and reopening yields the correct remaining time (or immediate alert if expired).
6. UI uses only the red/white/black palette and meets contrast requirements.
7. Settings persist after quitting and relaunching.

## 12. Milestones
| Milestone | Scope |
|-----------|-------|
| M1 | Menu bar item, timer engine, start/pause/reset |
| M2 | Alert popup + sound, phase transitions |
| M3 | Settings, persistence, launch at login |
| M4 | Visual polish to palette, accessibility, QA, packaging |

## 13. Risks & Open Questions
- Full-screen apps may hide floating panels → verify panel collection behavior (`.fullScreenAuxiliary`).
- Sleep/wake accuracy → mitigated by end-date model.
- Open: Should the menu bar show time text or icon only by default?
- Open: Distribution method (direct download vs. Mac App Store; signing/notarization)?
- Open: Custom sound upload in a later version?

## 14. Future Ideas (post-v1)
Daily session count, global hotkey, task label per session, Shortcuts/Focus-mode integration.
