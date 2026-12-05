# System Monitor Widget

A Quickshell system monitor for Omarchy / Hyprland. Displays CPU, memory, swap, network throughput, NVIDIA GPU telemetry, root filesystem usage, and top processes.

## Features

- Compact two-column metric cards with usage bars and history sparklines.
- Live CPU and memory readings from Linux procfs.
- Network download/upload rates from the active IPv4 default-route interface.
- NVIDIA GPU utilization, VRAM and temperature through nvidia-smi.
- Root filesystem usage through df.
- Top processes with CPU/memory sorting.
- Omarchy theme colors and Hyprland corner rounding.
- Standard floating toplevel window, movable with the configured Super + right mouse drag gesture.

## Install

Launch the shell with Quickshell:

    qs -p /path/to/system-monitor-widget/shell.qml

The local settings.json file is git-ignored. Defaults are 420 × 620; edit the settings adapter defaults or local settings to change dimensions and target screen.

## Usage

- Toggle the widget through the hw-card IPC target: show(), hide(), and toggle().
- Move it with Hyprland's Super + right mouse button drag gesture.
- Press Escape to close it.

## Metrics and sources

| Metric | Source | Notes |
|---|---|---|
| CPU | /proc/stat | Delta of cumulative CPU counters |
| RAM / swap | /proc/meminfo | RAM uses MemAvailable; values use QML real numbers to avoid 32-bit overflow |
| Network | /proc/net/route, /proc/net/dev | Lowest-metric active IPv4 default route; rates auto-scale |
| GPU | nvidia-smi | NVIDIA-only; invalid readings are not shown as valid values |
| Root disk | df -B1 --output=size,used,avail,pcent / | Byte-precision values |
| Processes | ps | Top five after excluding Quickshell and collection commands |

## Validation on Omarchy

Run qs --version and launch the widget from its repository path. Compare readings with top, free -b, df -B1 /, cat /proc/net/dev, and nvidia-smi.

Verify that CPU changes under load, RAM agrees with free -b, network rates respond to a known transfer, disk agrees with df, GPU agrees with nvidia-smi, and unavailable GPU telemetry is handled gracefully. Confirm Super + right mouse drag moves the floating window and Escape hides it.

Host-specific metrics must be validated on the target machine; unsupported or unavailable values must be reported as unavailable rather than fabricated.