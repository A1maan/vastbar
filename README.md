# VastBar

A native macOS menu bar app for monitoring your [Vast.ai](https://vast.ai) GPU instances and account balance — without leaving your desktop.

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue) ![Swift 6.1](https://img.shields.io/badge/Swift-6.1-orange) ![License: MIT](https://img.shields.io/badge/License-MIT-green)

## Features

- **Account balance** — see your Vast.ai credit at a glance in the menu bar
- **Live instance list** — GPU name, count, hourly rate, status, and uptime for every active instance
- **SSH quick-copy** — copy the full SSH command or host:port with one click
- **Auto-refresh** — configurable background polling (30 s / 1 min / 2 min / 5 min)
- **On-demand refresh** — data is fetched automatically each time you open the menu
- **Secure key storage** — API key is stored in the macOS Keychain, never in plaintext
- **Rate-limit aware** — respects Vast.ai 429 responses and backs off automatically
- **No Dock icon** — lives entirely in the menu bar (`LSUIElement`)

## Requirements

- macOS 13 Ventura or later
- Apple Silicon or Intel Mac
- A [Vast.ai](https://vast.ai) account with an API key

## Installation

### Build from source

```bash
git clone https://github.com/almaan/VastBar.git
cd VastBar
./make-app.sh
open VastBar.app
```

`make-app.sh` runs `swift build -c release` and assembles the `.app` bundle in the project root. Move `VastBar.app` to `/Applications` to keep it permanent.

### Auto-launch at login

After placing the app in `/Applications`:

1. Open **System Settings → General → Login Items**
2. Click **+** and add `VastBar.app`

## Usage

1. Launch VastBar — a small icon appears in your menu bar
2. Click the icon to open the dashboard
3. On first launch, click the **Settings** link at the bottom and paste your Vast.ai API key
4. Click **Save** — the app will immediately fetch your balance and instances

### Settings

| Option | Description |
|---|---|
| API Key | Your Vast.ai API key (stored in Keychain) |
| Refresh Interval | How often to poll in the background |

Get your API key from [console.vast.ai/account](https://console.vast.ai/account).

## Development

The project uses Swift Package Manager with two targets:

| Target | Role |
|---|---|
| `VastBar` | Executable — app entry point, menu bar setup, window controllers |
| `VastBarKit` | Library — models, API client, Keychain service, SwiftUI views |

### Build & test

```bash
# Debug build
swift build

# Run tests
swift test

# Release .app bundle
./make-app.sh
```

### Project structure

```
Sources/
├── VastBar/           # Executable target
│   ├── VastBarApp.swift
│   ├── SettingsWindowController.swift
│   └── Assets/
└── VastBarKit/        # Library target
    ├── App/AppState.swift
    ├── Models/VastModels.swift
    ├── Services/
    │   ├── VastAPIClient.swift
    │   ├── KeychainStore.swift
    │   └── RefreshCoordinator.swift
    └── UI/
Tests/
└── VastBarKitTests/
```

## License

MIT — see [LICENSE](LICENSE).
