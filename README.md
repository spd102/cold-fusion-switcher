 <p align="center">
  <img src="assets/branding/coldfusion-switcher-icon.png" alt="ColdFusion Switcher application icon" width="128">
</p>

<h1 align="center">ColdFusion Switcher</h1>

<p align="center">
  A lightweight native macOS utility for managing Adobe ColdFusion 2023 and 2025 development runtimes.
</p>

<p align="center">
  <strong>SwiftUI · macOS 15+ · Version 1.0.0</strong>
</p>

## Overview

ColdFusion Switcher provides a simple graphical interface for starting, stopping, and switching between locally installed Adobe ColdFusion development servers.

Designed for developers maintaining projects across multiple ColdFusion versions, the application eliminates the need to manually navigate installation directories and execute server commands in Terminal.

## Features

- **Runtime detection** — Identifies whether ColdFusion 2023 or ColdFusion 2025 is currently running.
- **Start and stop controls** — Manages either supported ColdFusion runtime.
- **Runtime switching** — Stops the active runtime before starting the selected version.
- **Conflict detection** — Detects conflicting runtimes and prevents additional startup attempts.
- **Server readiness checks** — Monitors runtime startup and verifies the expected ColdFusion version.
- **HTTP status monitoring** — Displays the local server's HTTP response code.
- **Native macOS interface** — Built using SwiftUI.

## Requirements

- macOS 15.0 or later.
- Adobe ColdFusion 2023 and/or ColdFusion 2025.
- macOS Shortcuts.
- Administrator authorization for ColdFusion start and stop operations.

The application expects the default installation locations:

- `/Applications/ColdFusion2023/`
- `/Applications/ColdFusion2025/`

**Compatibility note:** macOS 15.0 is the configured minimum deployment target. Functional testing on older supported macOS versions has not yet been completed.

## Installation

1. Download the latest application package from [GitHub Releases](https://github.com/spd102/cold-fusion-switcher/releases).
2. Extract `ColdFusion Switcher.app` from the ZIP archive.
3. Move the application into `/Applications` if desired.
4. Install and configure the required macOS Shortcuts.
5. Launch ColdFusion Switcher.

The v1.0.0 application is signed with an Apple Developer ID certificate and notarized by Apple.

### Configure macOS Shortcuts

ColdFusion Switcher uses four Shortcuts to execute privileged ColdFusion server operations:

- `Start ColdFusion 2023 Server`
- `Stop ColdFusion 2023 Server`
- `Start ColdFusion 2025 Server`
- `Stop ColdFusion 2025 Server`

Exported Shortcut files are available in the [`shortcuts/`](shortcuts/) directory.

Each Shortcut must use the expected name and be configured to run its shell script with administrator privileges.

See the [Shortcuts setup guide](shortcuts/README.md) for commands, configuration details, and authorization requirements.

**Note:** Installation of the exported Shortcuts on another Mac has not yet been fully validated.

## Usage

Launch ColdFusion Switcher to view the currently detected runtime, its status, and the local HTTP response code.

Use the available controls to start, stop, or switch between ColdFusion 2023 and ColdFusion 2025.

When switching runtimes, the application stops the currently running server before starting the selected version. It then waits for the expected runtime to become ready.

If conflicting ColdFusion runtimes are detected, the application displays a warning and prevents further startup operations.

## Development

ColdFusion Switcher is developed as a native macOS application using:

- Swift
- SwiftUI
- Xcode
- macOS Shortcuts

Runtime management logic is implemented in `ColdFusionService.swift`.

The application uses macOS Shortcuts to execute privileged operations rather than embedding administrator credentials or introducing a separate background service.

## Releases

**Latest release:** [ColdFusion Switcher v1.0.0](https://github.com/spd102/cold-fusion-switcher/releases/tag/v1.0.0)

The initial release includes runtime detection, start/stop operations, runtime switching, conflict detection, and server readiness monitoring.

Release packages are distributed through GitHub Releases rather than committed to the source repository.

---

## License

ColdFusion Switcher is released under the [MIT License](LICENSE).

Copyright (c) 2026 Sean Dyer.

## Disclaimer

ColdFusion Switcher is an independently developed utility and is not affiliated with, endorsed by, or sponsored by Adobe or Apple.

Adobe ColdFusion and macOS are separate products and remain subject to their respective licensing terms.

---

Built for local Adobe ColdFusion development on macOS.
