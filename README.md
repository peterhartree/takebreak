# So Break

A menu bar break reminder for macOS. Nudges you to take a break after an hour of continuous work, with escalating persistence if you keep snoozing.

<p align="center">
  <img src="Resources/screenshot.jpg" alt="So Break break reminder dialog">
</p>

## Features

- **Hourly reminders** — after 60 minutes of screen time, a friendly doge appears suggesting a break
- **Snooze** — dismiss with a 10-minute (then 5-minute) snooze; messages escalate the longer you go
- **Grace period** — "Take a break" starts a 2-minute countdown to wrap up, then prompts you to lock your screen
- **Media-aware** — defers alerts while you're on a video call or watching something (capped at 30 minutes past the deadline)
- **Focus timers** — start short or long focused work timers via the menu bar or Cmd+Option+T; a focus timer can bring a break forward but never push it back
- **Screen lock detection** — the timer resets automatically after the screen has been locked for a few minutes
- **Configurable timings** — adjust session length, warnings, snoozes, wrap-up time, media deferral, sounds, and focus timer presets from Settings
- **Hard to dodge** — break state survives quitting, killing, and relaunching the app; there is no Quit menu item. Pausing (up to 3 hours) and any settings change that weakens enforcement require typing a sequence of random words accurately first

## Install

```bash
brew install --cask peterhartree/sobreak/sobreak
```

Or build from source:

```bash
git clone https://github.com/peterhartree/sobreak.git
cd sobreak
./build.sh
open build/SoBreak.app
```

## Update

```bash
brew upgrade --cask sobreak
```

## Requirements

macOS 13.0 or later.

## How it works

So Break lives in your menu bar. The icon changes to show your current state:

- **●** — working normally
- **5m** (orange) — five minutes until break reminder
- **●** (red) — break is overdue
- **2:00** (cyan) — grace period countdown

The app resets its timer once your screen has been locked for a few minutes, so taking a break is as simple as locking up and walking away.

## Development

- `./build.sh` — release build; `./build.sh --debug` — 5-second work timer and short caps for testing (Cmd+Option+D debug preview exists in debug builds only)
- Tests: `swift Tests/SoBreakTests.swift`, and `swiftc -D TESTING -parse-as-library -framework Cocoa -framework SwiftUI -framework Combine -framework IOKit Sources/SoBreak.swift Tests/SettingsBehaviorTests.swift -o /tmp/settings-tests && /tmp/settings-tests`

## Note

The app is not codesigned or notarised. On first launch, right-click the app and choose "Open", or run:

```bash
xattr -cr /Applications/SoBreak.app
```

## Licence

MIT
