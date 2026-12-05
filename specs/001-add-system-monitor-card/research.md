# Research: System Monitor Card

**Feature**: System Monitor Card (Omarchy 4, Quickshell shell)
**Date**: 2026-12-05
**Host**: Arch Linux, Hyprland, Omarchy 4.5.0-3, Quickshell 0.3.2
**GPU**: NVIDIA GeForce GTX 1650 (4 GB VRAM)

## Method

All findings below were obtained by running the discovery commands listed in the plan input against this machine. No API, path, or output format was assumed without verification. This satisfies Constitution Principle IV (Verify, Don't Assume).

## Environment

| Item | Value | Source |
|------|-------|--------|
| Omarchy version | 4.5.0-3 | `pacman -Q omarchy` |
| Quickshell version | 0.3.2 (rev 2b4501a, Omarchy build) | `qs --version` |
| Hyprland | running; `decoration:rounding` = 0 (runtime), `looknfeel.conf` has `rounding = 8` | `hyprctl getoption`, `grep ~/.config/hypr` |
| Shell host | `~/.local/share/omathy/shell/shell.qml` (long-lived Quickshell process) | directory listing |
| User plugins dir | `~/.config/omathy/plugins/` (contains `oussema.media`) | directory listing |
| First-party plugins | `~/.local/share/omathy/shell/plugins/` (bar, panels, services, etc.) | directory listing |
| Default network interface | `enp7s0` (via 192.168.1.1) | `ip route show default` |
| Root filesystem | `/dev/mapper/root`, ext4 via crypt, 253 GB total | `df -B1 /` |
| Swap | zram0 (15.5 GB) | `lsblk` |
| hwmon sensors | hwmon0 through hwmon5 | `ls /sys/class/hwmon/` |

## Theme Data (verified by reading files)

### colors.toml (`~/.local/state/omathy/current/theme/colors.toml`)

All keys present:

| Key | Value |
|-----|-------|
| mode | "dark" |
| accent | #7aa2f7 |
| selection | #292e42 |
| muted | #414868 |
| background | #1a1b26 |
| dark_background | #13141c |
| darker_background | #0e0e14 |
| lighter_background | #24283b |
| foreground | #a9b1d6 |
| dark_foreground | #565f89 |
| light_foreground | #b4bee6 |
| bright_foreground | #c0caf5 |
| red | #f7768e |
| yellow | #e0af68 |
| orange | #eb927b |
| green | #9ece6a |
| cyan | #449dab |
| blue | #7aa2f7 |
| magenta | #ad8ee6 |
| brown | #75493d |
| bright_red | #ff7a93 |
| bright_yellow | #ff9e64 |
| bright_green | #b9f27c |
| bright_cyan | #0db9d7 |
| bright_blue | #7da6ff |
| bright_magenta | #bb9af7 |

### shell.toml (`~/.config/omathy/shell.toml`)

```
[font]
base-size = 12
```

### Theme directory (`~/.local/state/omathy/current/theme/`)

Contains colors.toml plus theme files for alacritty, foot, ghostty, helix, hyprland, kitty, neovim, obsidian, vim, vscode, wallpaper preview images, etc. Theme switches **replace the whole directory contents** (colors.toml is not watched by FileView; it is reloaded explicitly via shell IPC).

## Color.qml Singleton (verified by reading source)

**Path**: `/usr/share/omathy/shell/Commons/Color.qml`
**Import**: `import qs.Commons` or `import qs.Commons as Commons` → `Commons.Color`

**Color properties (foundational palette)**:
- `foreground`, `background`, `accent`, `urgent`, `muted`

**Surface color objects** (each with `background`, `text`, and often `border`):
- `Color.bar` — background, text, active
- `Color.popups` — background, text, border
- `Color.tooltip` — background, text, border
- `Color.notifications` — background, text, border, countdown
- `Color.menu` — background, text, border, scrim, selectedBackground, selectedText, selectedBorder
- `Color.polkit` — background, text, textError, border, borderError, accent, scrim
- `Color.lock` — background, text, placeholder, textError, border, borderActive, borderError, selection
- `Color.imagePicker` — text, selectedBorder, unselectedBorder

**Key functions**:
- `pick(key, fallback)` — reads a `section.key` value from `shellValues` (merged theme + user shell.toml)
- `composed(colorKey, alphaKey, colorFallback, alphaFallback)` — composes a color from a base-color key and its `-alpha` companion
- `loadColors(raw)` — parses colors.toml; maps `foreground`, `background`, `accent`, `muted`, `color0`→background fallback, `color7`→foreground fallback, `color4`→accent fallback, `color8`→muted fallback, `red`/`color1`→urgent
- `loadShell(raw)` / `loadUserShell(raw)` / `mergeShell()` — parses shell.toml and merges theme + user values
- `currentThemePath` — `~/.local/state/omathy/current/theme`

**FileView usage** (all `watchChanges: false` except user shell file):
- `colorsFile`: `currentThemePath + "/colors.toml"` → `onLoaded: loadColors(text())`
- `shellFile`: `currentThemePath + "/shell.toml"` → `onLoaded: loadShell(text())`
- `userShellFile`: `~/.config/omathy/shell.toml` → `watchChanges: true`, `onFileChanged: reload()`

**Theme switch behavior**: On a theme switch, the host pushes the new colors.toml/shell.toml payload explicitly through shell IPC. Color.qml does NOT watch colors.toml for changes — the consumer must listen for the IPC/theme-switch signal and re-read.

## Style.qml Singleton (verified by reading source)

**Path**: `/usr/share/omathy/shell/Commons/Style.qml`
**Import**: `import qs.Commons` or `import qs.Commons as Commons` → `Commons.Style`

**`cornerRadius: 0`** — integer property, mirrors Hyprland `decoration:rounding`. Updated by running `hyprctl -j getoption decoration:rounding` via a `Process` + `StdioCollector` on startup, and re-queried on `Hyprland` `configreloaded` events (with a 200 ms debounce timer).

**Spacing tokens** (all integers, px):
- hairline=1, xxs=2, xs=3, sm=4, md=6, lg=8, xl=10, xxl=12, xxxl=14, huge=18
- controlGap=8, controlPaddingX=10, controlPaddingY=6, inputPaddingY=7, controlHeight=28
- popupRowHeight=28, dropdownWidth=240, searchableDropdownWidth=260, numberFieldWidth=120
- searchablePopupMinHeight=220, rowGap=8, rowPaddingX=12, labelGap=4, panelGap=14, panelPadding=18, popupPadding=14

**Typography** (fontFamily = "monospace", fontBaseSize = 12):
- font.caption=10, font.bodySmall=11, font.body=12, font.subtitle=13, font.title=14, font.heading=16, font.display=24, font.displayLarge=28
- font.iconSmall, font.icon, font.iconLarge=18

**Bar dimensions**:
- bar.sizeHorizontal=26, bar.sizeVertical=28, bar.iconSlot=27, bar.iconCanvas=16, bar.iconFont=13, bar.iconSize=12, bar.statusSlot=21

**`applyShellValues(values)`** — applies `[font]`, `[bar]`, `[spacing]`, `[controls]`/`[style]` sections from the merged shell.toml dict. Called by Color.loadShell so one parse feeds both singletons.

**`Style.font.family`** = "monospace" — resolves to the fontconfig alias `omarchy-font-set` writes. Satisfies Constitution Principle VII (monospace numbers).

## Hardware Data Sources (verified by running commands)

### CPU
- Source: `/proc/stat` (first line: `cpu  user nice system idle iowait irq softirq steal guest guest_nice`)
- Method: delta between two samples; percent = (total - idle) / total * 100
- File-based, no process spawn. Satisfies Constitution Principle V (prefer /proc over spawning).

### RAM / Swap
- Source: `/proc/meminfo` (`MemTotal`, `MemAvailable`, `SwapTotal`, `SwapFree`)
- RAM percent = (MemTotal - MemAvailable) / MemTotal * 100
- Swap percent = (SwapTotal - SwapFree) / SwapTotal * 100 (guard divide-by-zero when SwapTotal = 0)
- File-based, no process spawn.

### Network
- Default interface: `enp7s0` (from `ip route show default`)
- Source: `/proc/net/dev` (bytes fields: field 2 = rx bytes, field 10 = tx bytes)
- Rate = delta_bytes / elapsed_ms * 1000 → B/s, auto-scaled to KB/s or MB/s
- File-based, no process spawn. Interface re-detected when default route changes.
- Current counters: enp7s0 rx=491457699 tx=87727929

### Disk (root only)
- Source: `df -B1 /` (1-byte blocks)
- Output verified: `/dev/mapper/root 253893804032 177262678016 74452774912 71% /`
- Process spawn: `df`, every 5 s (within the "no more than every 2 s" rule for non-critical data)
- Optional read/write rate: nice-to-have, out of scope for v1

### GPU (NVIDIA GTX 1650)
- `nvidia-smi -L`: `GPU 0: NVIDIA GeForce GTX 1650 (UUID: GPU-802a90de-...)`
- Single-shot query (verified):
  `NVIDIA GeForce GTX 1650, 7, 827, 4096, 46` → name, util.gpu=7%, memory.used=827 MB, memory.total=4096 MB, temperature.gpu=46 °C
- Streaming mode (`-lms 2000`): **verified working** — outputs one CSV line per 2-second interval (exit 124 from timeout is expected; `-lms` runs continuously)
- **Design decision**: ONE long-lived `nvidia-smi ... -lms 2000` process parsed with `SplitParser`, never respawned per sample. Satisfies Constitution Principle V.
- If `nvidia-smi` is missing → hide GPU section (graceful degradation, Principle VI).

### Top processes
- Command: `ps -eo pid,comm,%cpu,%mem --sort=-%cpu` (top 5)
- Every 3 s (allowed by FR-1: "top processes may refresh every 3 seconds")
- Never overlapping runs; exclude monitor's own process and data-collection commands
- Process spawn: `ps`, every 3 s

## QML Module Availability (verified)

| Type | Module | Status | Evidence |
|------|--------|--------|----------|
| Process | Quickshell (core) | ✓ | Used in Style.qml |
| FileView | Quickshell.Io | ✓ | `/usr/lib/qt6/qml/Quickshell/Io/FileView.qml` |
| SplitParser | Quickshell.Io | ✓ | In `quickshell-io.qmltypes`, used by bar/monitor plugins |
| StdioCollector | Quickshell.Io | ✓ | Child of Process in Style.qml |
| IpcHandler | Quickshell.Io | ✓ | In `quickshell-io.qmltypes`, used by ShellIpc.qml |
| PanelWindow | Quickshell._Window | ✓ | In `quickshell-window.qmltypes` |
| Hyprland | Quickshell.Hyprland | ✓ | `/usr/lib/qt6/qml/Quickshell/Hyprland/` |
| BarWidget | qs.Ui | ✓ | Used by oussema.media, omarchy.clock, etc. |
| Panel | qs.Ui | ✓ | Used by omarchy.monitor panel |

All QML types the plan references exist on this machine. No invented APIs.

## Plugin System (verified)

`omarchy plugin validate <folder>` validates a plugin manifest against the schema.

**Manifest format** (example: omarchy.clock):
```json
{
  "schemaVersion": 1,
  "id": "omarchy.clock",
  "name": "Clock",
  "version": "1.0.0",
  "author": "Omarchy",
  "description": "...",
  "kinds": ["bar-widget"],
  "entryPoints": { "barWidget": "BarWidget.qml" },
  "barWidget": { "displayName": "...", "description": "...", "category": "...", "allowMultiple": false }
}
```

**User plugins** live at `~/.config/omathy/plugins/<id>/`. First-party plugins at `~/.local/share/omathy/shell/plugins/`.

**Bar widget API** (`BarWidget` from `qs.Ui`):
- `moduleName` — plugin id string
- Receives `bar` property with `barForeground`, `barBackground` colors from the host
- Clickable from the bar; can open a popup/panel

**Panel API** (`Panel` from `qs.Ui`):
- `moduleName`, `ipcTarget`, `manageIpc` properties
- Floating overlay window; can be shown/hidden

**IPC pattern** (`ShellIpc.qml` + `IpcRegistry.qml` singleton):
- `IpcHandler` declares callable functions; `IpcRegistry.register(handler)` exposes them
- Shell calls `omarchy-shell shell summon <id> ...` or IPC over socket
- `omarchy plugin enable <id> [placement]` enables a bar widget

## Bar Configuration

`~/.config/omathy/shell.json` controls bar layout:
```json
{
  "version": 1,
  "bar": {
    "position": "top",
    "background": "opaque",
    "layout": {
      "left": [{ "id": "omarchy.menu" }],
      "center": [{ "id": "omarchy.clock", "format": "HH:mm" }],
      "right": [{ "id": "omarchy.audio" }]
    }
  }
}
```
Widget placement sections: left, centerBegin, center, centerEnd, right. `omarchy plugin enable <id> [placement]` adds a widget.

## Theme Switch & Rounding Change Notification

- **Theme switch**: Host pushes new colors.toml/shell.toml through shell IPC. Color.qml re-parses via `loadColors`/`loadShell` → `mergeShell()` → `Style.applyShellValues()`. Consumers bind to `Commons.Color.*` and `Commons.Style.cornerRadius`; changes propagate automatically through QML bindings.
- **Rounding change**: `Style.qml` listens for Hyprland `configreloaded` event, re-runs `hyprctl getoption decoration:rounding`, updates `cornerRadius`. 200 ms debounce timer.
- Both are event-driven (no polling needed). Latency well under 2 s (Principle II, SC-2, SC-3).

## Design Decision: Option A (Omathy Plugin)

**Chosen**: Option A — an Omathy 4 plugin (bar-widget + attached panel) using `Commons.Color` and `Commons.Style` singletons.

**Evidence supporting Option A**:
1. `BarWidget` QML type exists (`qs.Ui`) and is used by all first-party bar widgets (clock, audio, network, etc.)
2. `Panel` QML type exists (`qs.Ui`) and is used by omarchy.monitor panel
3. `Commons.Color` and `Commons.Style` singletons exist and expose all needed tokens (colors, cornerRadius, spacing, typography)
4. `omarchy plugin validate` exists to validate the manifest
5. User plugins live at `~/.config/omathy/plugins/<id>/` — writing there respects Constitution Principle III (host respect)
6. Theme/rounding changes propagate via QML bindings to Color/Style singletons — satisfies Principles I and II without polling
7. The oussema.media plugin proves the user-plugin workflow works on this machine

**Option B (standalone Quickshell config)** is the fallback only if discovery proves Option A impossible. Discovery did not prove it impossible — Option A is viable.

## Planned Structure

**Plugin directory**: `~/.config/omathy/plugins/hwcard.system-monitor/`

```
hwcard.system-monitor/
├── manifest.json          # plugin manifest (bar-widget kind)
├── BarWidget.qml          # bar widget entry point (toggle button)
├── Panel.qml              # floating panel (the card UI)
├── services/
│   ├── CpuMemService.qml  # CPU + RAM from /proc/stat, /proc/meminfo
│   ├── NetworkService.qml # network from /proc/net/dev, interface detection
│   ├── DiskService.qml    # root disk via df every 5 s
│   ├── GpuService.qml     # GPU via long-lived nvidia-smi -lms 2000 + SplitParser
│   └── TopProcessesService.qml # top 5 via ps every 3 s
├── ui/
│   ├── Card.qml           # root card (Panel content)
│   ├── StatRow.qml        # label + value + usage bar row
│   ├── UsageBar.qml       # severity-colored bar (3 thresholds)
│   ├── Sparkline.qml      # short history graph (60 points)
│   └── ProcessList.qml    # top 5 processes with sort toggle
└── theme/
    └── ThemeAdapter.qml   # adapts Color/Style singletons to UI tokens
```

**Services as singletons**, UI components separate (Principle VII: QML files under 200 lines, one responsibility each; services separate from UI components).

**Theme adapter layer**: UI never reads `colors.toml` or runs `hyprctl` directly. It binds to `Commons.Color.*` and `Commons.Style.cornerRadius`. The ThemeAdapter exposes theme-derived colors and radius as QML properties.

## Data Sources Summary

| Metric | Source | Method | Cadence | Process spawn? |
|--------|--------|--------|---------|----------------|
| CPU | /proc/stat | delta, file read | 2 s | No |
| RAM | /proc/meminfo | file read | 2 s | No |
| Swap | /proc/meminfo | file read | 2 s | No |
| Network | /proc/netdev | delta, file read | 2 s | No |
| Disk (root) | `df -B1 /` | parse output | 5 s | Yes (df) |
| GPU | `nvidia-smi -lms 2000` | SplitParser, long-lived process | 2 s | Yes (one long-lived) |
| Top processes | `ps -eo ...` | parse output, top 5 | 3 s | Yes (ps) |

All spawns respect Constitution Principle V (no process more often than every 2 s; no overlapping runs; long-lived streaming preferred over repeated spawns).

## Constitution Check (pre-design)

| Principle | Status | How the design satisfies it |
|-----------|--------|------------------------------|
| I. Theme Fidelity | PASS | Colors/rounding from Commons.Color/Commons.Style singletons; one FALLBACK palette with warning log |
| II. Live Updates | PASS | Event-driven via Color/Style singletons + Hyprland configreloaded; < 2 s |
| III. Host Respect | PASS | Only creates files in `~/.config/omathy/plugins/hwcard.system-monitor/`; never edits Omarchy-owned files |
| IV. Verify, Don't Assume | PASS | All APIs/paths/commands verified against this machine (this research.md) |
| V. Performance Budget | PASS | File-based sources (/proc, /sys via FileView); one long-lived nvidia-smi; no overlapping runs; df every 5 s; ps every 3 s |
| VI. Graceful Degradation | PASS | Missing nvidia-smi → hide GPU section; missing data → "n/a"; no repeating errors |
| VII. Small Units | PASS | QML files < 200 lines; services separate from UI |
| VIII. Honest Verification | PASS | All claims in this research.md verified by running commands |
| IX. Blocked Rule | PASS | Documented process for falling back to Option B if Option A fails |
