# ColdFusion Runtime Shortcuts

ColdFusion Switcher uses macOS Shortcuts to perform privileged
ColdFusion start and stop operations.

The application currently supports ColdFusion 2023 and ColdFusion 2025.

## Required Shortcuts

### ColdFusion 2023

#### Start ColdFusion 2023 Server

Run Shell Script:

    cd /Applications/ColdFusion2023/cfusion/bin && ./coldfusion start

Configuration:

- Shell: zsh
- Run as Administrator: Enabled

#### Stop ColdFusion 2023 Server

Run Shell Script:

    cd /Applications/ColdFusion2023/cfusion/bin && ./coldfusion stop

Configuration:

- Shell: zsh
- Run as Administrator: Enabled

### ColdFusion 2025

#### Start ColdFusion 2025 Server

Run Shell Script:

    cd /Applications/ColdFusion2025/cfusion/bin && ./coldfusion start

Configuration:

- Shell: zsh
- Run as Administrator: Enabled

#### Stop ColdFusion 2025 Server

Run Shell Script:

    cd /Applications/ColdFusion2025/cfusion/bin && ./coldfusion stop

Configuration:

- Shell: zsh
- Run as Administrator: Enabled

## Application Dependency

`ColdFusionService.swift` invokes these shortcuts by their exact names:

    Start ColdFusion 2023 Server
    Stop ColdFusion 2023 Server
    Start ColdFusion 2025 Server
    Stop ColdFusion 2025 Server

The shortcut names therefore form part of the application's runtime
configuration and should not be changed without updating the Swift service.

Exported copies of the required shortcuts are stored in this directory
for installation on another Mac or recovery of the local Shortcuts
configuration.

## macOS Authorization

The shortcuts require administrator privileges.

macOS Shortcuts manages the privileged helper and authorization.
Do not store administrator passwords or credentials in this repository.

On a new Mac, macOS may prompt to install or authorize the Shortcuts
privileged helper the first time one of these shortcuts is run.
