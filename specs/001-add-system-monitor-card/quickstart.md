# Quickstart: System Monitor Card

**Feature**: System Monitor Card
**Date**: 2026-12-05
**Purpose**: How to install, run, and validate each success criterion (SC-1..SC-5). This is a validation/run guide — no implementation code.

## Prerequisites (verified present on this machine)

- Omarchy 4.5.0-3, Quickshell 0.3.2, Hyprland running
- `nvidia-smi` installed (GTX 1650 detected)
- `ps`, `df` available
- QML modules: Process, FileView, SplitParser, StdioCollector, IpcHandler, PanelWindow, BarWidget, Panel, Commons.Color, Commons.Style

## Installation

1. Create the plugin directory:
   ```sh
   mkdir -p ~/.config/omarchy/plugins/hwcard.system-monitor/{services,ui,theme}
   ```

2. Add the manifest (`manifest.json`) declaring kind `bar-widget` with entry point `BarWidget.qml`.

3. Add the QML files per the project structure in `plan.md`:
   - `BarWidget.qml` — bar widget toggle button
   - `Panel.qml` — floating panel card UI
   - `services/*.qml` — five service singletons
   - `ui/*.qml` — five UI components
   - `theme/ThemeAdapter.qml` — theme token adapter

4. Register and enable the plugin:
   ```sh
   omarchy plugin validate ~/.config/omarchy/plugins/hwcard.system-monitor
   omarchy plugin enable hwcard.system-monitor
   ```

5. The bar widget appears in the Omarchy bar. Click it to open the card; press Escape or click outside to close. If the plugin route does not work, the fallback is an IPC command (document the line to add; do not edit user keybinding files — per the clarification decision and Constitution Principle III).

## Validation: SC-1 — Idle CPU < 1.5% of one core

**Run**: Open the card and leave it idle. Observe CPU via `top` or Hyprland's process monitor.
**Expected**: The `hwcard`-related Quickshell process shows < 1.5% CPU while the card is open; near zero while closed.
**How to measure**: `top -p $(pgrep omarchy-shell)` or watch the Quickshell process CPU column.

## Validation: SC-2 — Theme switch reflected in < 2 s (light + dark)

**Run**:
1. Open the card on the current (dark) theme.
2. Switch to a light theme (via Omarchy theme switcher).
3. Observe card colors update.
4. Switch back to dark; observe colors revert.

**Expected**: Colors match the new theme in both directions, within 2 s, no restart.
**Verification**: Time the switch visually; compare card background/text against `Commons.Color.background`/`foreground` from Color.qml.

## Validation: SC-3 — Rounding 0 → 12 reflected in < 2 s

**Run**:
1. Set `decoration:rounding = 0` in Hyprland config; reload Hyprland.
2. Open the card; observe sharp (0 radius) corners.
3. Set `decoration:rounding = 12`; reload Hyprland.
4. Observe card corners round to 12 px.

**Expected**: Corner radius updates within 2 s, no restart.
**Verification**: `hyprctl getoption decoration:rounding -j` should return `"int": 12`; card corners match.

## Validation: SC-4 — Values within 5% of top/free/df/known download

**Run**:
1. Open the card. Note displayed CPU, RAM, swap, disk, network values.
2. Run `top` (CPU), `free` (RAM/swap), `df -B1 /` (disk), and start a known download (network).
3. Compare each displayed value against the reference.

**Expected**: Each value within 5% of its reference.
**Notes**: Network rate compare against a known download at a fixed interval; allow for sampling delta differences.

## Validation: SC-5 — Zero repeated error messages in 5 minutes

**Run**:
1. Open the card and leave it running for 5 minutes.
2. Watch the shell log (Quickshell console output / journal for omarchy-shell).

**Expected**: No repeated error messages. Single startup errors (e.g., nvidia-smi missing → GPU hidden) are acceptable; repeating errors are not.
**Edge cases to test during the 5 minutes**:
- No network connection (network shows "n/a")
- VPN or interface change mid-session (interface re-detects)
- NVIDIA driver not loaded / nvidia-smi missing (GPU section hidden)
- Theme files temporarily missing during a theme switch (card uses last-known values or FALLBACK with one warning)
- Very long process names (truncated, no crash)
- Process using >100% CPU on multi-core (shown as-is, not clamped)

## Uninstall / Rollback

Remove the plugin directory and disable the plugin:
```sh
omarchy plugin disable hwcard.system-monitor
rm -rf ~/.config/omarchy/plugins/hwcard.system-monitor
```
No Omarchy-owned files are modified (Constitution Principle III). Rollback is immediate and complete.
