# ColdFusion 2023 Shortcuts

ColdFusion Switcher uses macOS Shortcuts to perform privileged
ColdFusion 2023 start and stop operations.

## Required Shortcuts

### Start ColdFusion 2023 Server

Run Shell Script:

    cd /Applications/ColdFusion2023/cfusion/bin && ./coldfusion start

Configuration:

- Run as Administrator: Enabled

### Stop ColdFusion 2023 Server

Run Shell Script:

    cd /Applications/ColdFusion2023/cfusion/bin && ./coldfusion stop

Configuration:

- Run as Administrator: Enabled

## Application Dependency

`ColdFusionService.swift` invokes these shortcuts by their exact names:

    Start ColdFusion 2023 Server
    Stop ColdFusion 2023 Server

The shortcut names therefore form part of the application's runtime
configuration and should not be changed without updating the Swift service.

## macOS Authorization

The shortcuts require administrator privileges.

macOS Shortcuts manages the privileged helper and authorization.
Do not store administrator passwords or credentials in this repository.

On a new Mac, macOS may prompt to install or authorize the Shortcuts
privileged helper the first time one of these shortcuts is run.
