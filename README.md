# System Monitor Widget

A Quickshell system monitor widget for Omarchy / Hyprland. It displays CPU, memory, swap, network throughput, NVIDIA GPU telemetry, root filesystem usage, and the busiest processes directly on the desktop.

## Features

- Compact NeoHtop-inspired resource overview with two-column metric tiles.
- CPU and memory history sparklines, usage bars, and clear unavailable states.
- Network download/upload rates from the active IPv4 default-route interface.
- NVIDIA GPU utilization, VRAM and temperature through nvidia-smi.
- Root filesystem usage through df.
- Top processes with CPU/memory sorting.
- Omarchy theme colors and Hyprland corner rounding.
- Desktop layer-shell surface: above the wallpaper, below normal application windows and the top panel/dock.

## Install

Launch the shell with Quickshell:

    qs -p /path/to/system-monitor-widget/shell.qml

The local settings.json file is git-ignored. Defaults are 420 × 620. Edit settings.json to adjust the widget size and top/right offsets:

    {
      "screenName": "",
      "corner": "top-right",
      "offsetX": 30,
      "offsetY": 75,
      "width": 420,
      "height": 620
    }

The widget is a layer-shell desktop surface, not a normal application window. Hyprland's Super + right mouse drag applies to regular toplevel windows and therefore does not move this widget. Adjust offsetX/offsetY in settings.json to reposition it.

## Usage

- Toggle the widget through the hw-card IPC target: show(), hide(), and toggle().
- Restart/reload the Quickshell config after changing settings.json.
- The widget does not take keyboard focus and stays behind normal application windows.

## Metrics and sources

| Metric | Source | Notes |
|---|---|---|
| CPU | /proc/stat | Delta of cumulative CPU counters |
| RAM / swap | /proc/meminfo | RAM uses MemAvailable; values use QML real numbers to avoid 32-bit overflow |
| Network | /proc/net/route, /proc/net/dev | Lowest-metric active IPv4 default-route interface; rates auto-scale |
| GPU | nvidia-smi | NVIDIA-only; invalid readings are not shown as valid values |
| Root disk | df -B1 --output=size,used,avail,pcent / | Byte-precision values |
| Processes | ps | Top five after excluding Quickshell and collection commands |

## Validation on Omarchy

Run qs --version and launch the widget from its repository path. Compare readings with top, free -b, df -B1 /, cat /proc/net/dev, and nvidia-smi.

Verify that CPU changes under load, RAM agrees with free -b, network rates respond to a known transfer, disk agrees with df, GPU agrees with nvidia-smi, and unavailable GPU telemetry is handled gracefully. Confirm the widget stays on the desktop behind normal application windows and that the configured offsets place it clear of the dock/panel.

Host-specific metrics and layer-shell behavior must be validated on the target machine; unsupported or unavailable values must be reported as unavailable rather than fabricated.
