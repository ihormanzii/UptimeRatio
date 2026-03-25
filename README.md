# UptimeRatio

UptimeRatio is a lightweight macOS menu bar app that shows the current session uptime directly in the status bar as `XdYhZm`.

## Features

- Displays uptime directly in the macOS status bar
- Updates automatically every 30 seconds
- Uses the current console user's session login time when available
- Falls back to system uptime if a session login record is not available
- Includes a menu with `About UptimeRatio` and `Quit`
- Includes a custom About window with version, author, GitHub link, and license details

## How It Works

The app runs as an accessory app, so it does not appear as a regular Dock-based windowed application.

- `UptimeRatio/UptimeRatioApp.swift`
  - Creates the menu bar status item with `NSStatusItem`
  - Attaches the app menu and About window
- `UptimeRatio/ContentView.swift`
  - Contains `SessionUptimeModel`
  - Resolves session uptime from the current console user and `utmpx`
  - Refreshes the displayed value on a timer

The displayed format is:

```text
1d4h23m
```

## Requirements

- macOS
- Xcode 16+
- SwiftUI + AppKit

## Run

1. Open `UptimeRatio.xcodeproj` in Xcode.
2. Build and run the `UptimeRatio` target.
3. Look for the uptime text in the macOS status bar.

## Usage

- Click the status bar item to open the menu.
- Select `About UptimeRatio` to open the About window.
- Select `Quit` to exit the app.

## License

MIT License. See [LICENSE](/Users/ihormanzii/Developer/UptimeRatio/LICENSE).
