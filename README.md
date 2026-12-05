# hwcard.system-monitor — System Monitor Card for Omarchy 4

A live hardware-usage card for the Omarchy 4 desktop (Arch Linux, Hyprland,
Quickshell shell). Shows CPU, RAM, swap, network, GPU (GTX 1650), root disk,
and top-5 processes at a glance. Colors and corner radius follow the active
Omarchy theme automatically.

## Install

```sh
# The plugin files are installed at:
#   ~/.config/omarchy/plugins/hwcard.system-monitor/

# Validate the plugin manifest:
omarchy plugin validate ~/.config/omarchy/plugins/hwcard.system-monitor

# Enable the bar widget:
omarchy plugin enable hwcard.system-monitor
```

## Usage

- **Open/Close**: Click the "SM" bar widget to open the card. Press `Escape` or click outside the card to close it.
- **Keybindings**: The plugin does **not** edit your keybinding files. To bind a key, add the IPC command to your Hyprland config:
  ```
  bind = $mainMod, S, exec, omarchy-shell shell summon hwcard.system-monitor toggle
  ```
- **Theme**: Colors and corner radius follow the active Omarchy theme. Theme
  switches and rounding changes are reflected within 2 seconds without restart.

## Displayed Metrics

| Section | Metric | Source |
|---------|--------|--------|
| CPU | Utilization % | `/proc/stat` |
| RAM | Used / Total / % | `/proc/meminfo` |
| Swap | Used / Total / % | `/proc/meminfo` |
| Net | Download rate (auto-scaled B/s, KB/s, MB/s) | `/proc/net/dev` |
| GPU | Utilization %, VRAM used/total, Temp (°C) | `nvidia-smi` |
| Disk / | Used / Total / % | `df -B1 /` |
| Processes | Top 5 by CPU/MEM | `ps` |

## Units

- Temperature: Celsius
- Network rates: auto-scaled B/s → KB/s → MB/s
- Storage: bytes → GB

## Graceful Degradation

- If `nvidia-smi` is missing, the GPU section is hidden.
- If any data source is unavailable, that metric shows "n/a".
- The widget never crashes and never logs repeating errors.

## Theme Fidelity

- All colors and corner radius come from the Omarchy host
  (`Commons.Color` / `Commons.Style` singletons).
- The only hardcoded values are a clearly marked FALLBACK palette, used when
  theme data is unreadable (logs a one-time warning).

## Host Respect

- All plugin files live under `~/.config/omarchy/plugins/hwcard.system-monitor/`
- No Omarchy-owned files are edited (no changes to `~/.local/share/omarchy`,
  system packages, or existing user configs).

## Performance

- Idle CPU: < 1.5% of one core while open; near zero while closed.
- File-based sources (/proc, /sys) where possible; no process spawned more
  often than every 2 seconds.
- GPU uses one long-lived `nvidia-smi -lms 2000` stream (never respawned).
