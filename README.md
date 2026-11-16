# DPBrightness

Simple macOS watcher that raises the MacBook display to full brightness when an external display is connected over DisplayPort or HDMI, then restores the previous brightness when it disconnects.

Current status: the scripted brightness automation in this repository is not functional yet on macOS and is kept here as a work in progress.

## Requirements

- macOS

## Install

1. Make the script executable:

```bash
chmod +x ./monitor-brightness.swift ./brightnessctl.sh ./install.sh ./uninstall.sh
```

2. Install and load the LaunchAgent:

```bash
./install.sh
```

The installer copies the helper scripts into `~/Library/Application Support/DPBrightness/` and generates the LaunchAgent there at install time.

## Notes

- The script is event-driven using the display reconfiguration callback.
- The watcher now calls `brightnessctl.sh`, which uses macOS brightness keys to set an absolute percentage.

## Uninstall

```bash
./uninstall.sh
```
