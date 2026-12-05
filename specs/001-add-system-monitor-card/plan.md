# Implementation Plan: System Monitor Card

**Branch**: `[001-add-system-monitor-card]` | **Date**: 2026-12-05 | **Spec**: `specs/001-add-system-monitor-card/spec.md`

**Input**: Feature specification from `specs/001-add-system-monitor-card/spec.md`

## Summary

Build a System Monitor card for Omarchy 4 that shows live CPU, RAM, swap, network, GPU (GTX 1650), root disk, and top-5 processes in a theme-native widget. Implemented as an Omarchy 4 plugin (bar-widget + floating panel) at `~/.config/omarchy/plugins/hwcard.system-monitor/`, using the host's `Commons.Color` and `Commons.Style` singletons so colors and corner radius follow the active theme automatically. Data is gathered from `/proc` and `/sys` (file-based, no process spawn where possible) plus one long-lived `nvidia-smi -lms 2000` stream for GPU and `ps`/`df` for processes/disk. Falls back to a standalone Quickshell config (Option B) only if the plugin route proves impossible.

## Technical Context

**Language/Version**: QML (QtQuick) via Quickshell 0.3.2 (Omarchy build)

**Primary Dependencies**: Quickshell core, Quickshell.Io (FileView, SplitParser, StdioCollector, IpcHandler), Quickshell.Hyprland, qs.Ui (BarWidget, Panel), qs.Commons (Color, Style singletons), nvidia-smi, ps, df

**Storage**: None (no persistence; in-memory history ring buffer of 60 points only)

**Testing**: Manual validation against success criteria (SC-1..SC-5) using `top`, `free`, `df`, a known download, and theme-switch observation

**Target Platform**: Linux desktop (Arch Linux, Hyprland, Omarchy 4, Quickshell shell)

**Project Type**: desktop-app (Omarchy shell plugin: bar-widget + panel)

**Performance Goals**: Idle CPU < 1.5% of one core while open; near zero while closed; theme/rounding updates < 2 s

**Constraints**: No process spawned more often than every 2 s; no overlapping process runs; one long-lived streaming process for GPU; QML files under 200 lines; services separate from UI; never edit Omarchy-owned files

**Scale/Scope**: Single machine, single user; root disk only; top 5 processes; GTX 1650 GPU only

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate Requirement | Status |
|-----------|------------------|--------|
| I. Theme Fidelity | No hardcoded colors/corner radii in UI; from Color/Style singletons; one FALLBACK palette with warning | PASS — design uses Commons.Color/Commons.Style exclusively; FALLBACK documented in contracts |
| II. Live Updates | Theme/rounding changes visible within 2 s, no restart | PASS — event-driven via Color/Style QML bindings + Hyprland configreloaded listener |
| III. Host Respect | Only create files in project + plugin dir; never edit Omarchy-owned files; backup before overwrite | PASS — plugin at `~/.config/omarchy/plugins/hwcard.system-monitor/` only; no edits to `~/.local/share/omarchy` or system packages |
| IV. Verify, Don't Assume | Confirm APIs/paths/commands exist; record in research.md | PASS — research.md documents all verified findings |
| V. Performance Budget | Idle < 1.5% core; file-based over spawning; no process > every 2 s; no overlapping runs; long-lived streaming preferred | PASS — /proc file-based; one long-lived nvidia-smi; df 5 s; ps 3 s |
| VI. Graceful Degradation | Missing source hides section or shows "n/a"; no crashes; no repeating errors | PASS — nvidia-smi missing → hide GPU; unavailable metric → "n/a" |
| VII. Small Units | QML files < 200 lines; one responsibility each; services separate from UI | PASS — service/per-file structure documented |
| VIII. Honest Verification | Nothing reported working unless run and observed | PASS — research.md only contains verified findings |
| IX. Blocked Rule | After 3 failed attempts, document, choose simplest fallback, continue | PASS — Option B fallback documented |

**No Constitution violations. Gate passes.**

## Project Structure

### Documentation (this feature)

```text
specs/001-add-system-monitor-card/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (discovery findings)
├── data-model.md        # Phase 1 output (metric definitions)
├── quickstart.md        # Phase 1 output (install/run/validate)
├── contracts/           # Phase 1 output (service/UI property interfaces)
│   ├── service-contract.md
│   └── theme-adapter-contract.md
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root / plugin install target)

```text
# Plugin installed at ~/.config/omarchy/plugins/hwcard.system-monitor/
hwcard.system-monitor/
├── manifest.json          # Omarchy plugin manifest (kind: bar-widget)
├── BarWidget.qml          # Bar widget: toggle button, opens/closes panel
├── Panel.qml              # Floating panel: the card UI, anchored to focused monitor
├── services/
│   ├── CpuMemService.qml  # CPU + RAM + Swap from /proc/stat and /proc/meminfo
│   ├── NetworkService.qml # Network rates from /proc/net/dev, auto interface detection
│   ├── DiskService.qml    # Root disk usage via df -B1 / every 5 s
│   ├── GpuService.qml     # GPU via long-lived nvidia-smi -lms 2000 + SplitParser
│   └── TopProcessesService.qml  # Top 5 processes via ps every 3 s
├── ui/
│   ├── Card.qml           # Root card: layout, severity bars, sparklines, process list
│   ├── StatRow.qml        # One metric row: label, value, usage bar
│   ├── UsageBar.qml       # Severity-colored bar (<60 / 60-85 / >85)
│   ├── Sparkline.qml      # 60-point history graph
│   └── ProcessList.qml    # Top 5 processes, CPU/memory sort toggle
└── theme/
    └── ThemeAdapter.qml   # Adapts Commons.Color/Commons.Style to UI-facing tokens
```

**Structure Decision**: Single plugin project with `services/`, `ui/`, and `theme/` subdirectories. Services are QML singletons separate from UI components (Principle VII). All files under `~/.config/omarchy/plugins/hwcard.system-monitor/` — inside the plugin/config directory named by this plan, satisfying Principle III.

## Complexity Tracking

> Fill ONLY if Constitution Check has violations that must be justified

No violations; no complexity tracking needed.

## Phase 0 — Research

Complete. All findings recorded in `research.md`. All NEEDS CLARIFICATION items from the spec were resolved by the user's clarification decisions (placement, toggle, disk, GPU, units, process exclusion, hostname/uptime) and by direct discovery of the host environment. No unresolved clarifications remain.

## Phase 1 — Design & Contracts

Complete. See `data-model.md`, `contracts/service-contract.md`, `contracts/theme-adapter-contract.md`, and `quickstart.md`.

## Post-Design Constitution Check (re-evaluation)

| Principle | Status | Evidence in design artifacts |
|-----------|--------|------------------------------|
| I. Theme Fidelity | PASS | ThemeAdapter binds to Commons.Color/Commons.Style; no hardcoded colors/radii in UI; FALLBACK palette defined in theme-adapter contract with warning-log requirement |
| II. Live Updates | PASS | Event-driven QML bindings; no polling for theme/rounding; Hyprland configreloaded listener |
| III. Host Respect | PASS | Plugin only at `~/.config/omarchy/plugins/hwcard.system-monitor/`; no edits to Omarchy-owned paths |
| IV. Verify, Don't Assume | PASS | research.md records every verified API/path/command |
| V. Performance Budget | PASS | File-based sources; one long-lived nvidia-smi; no overlapping runs; cadence within limits |
| VI. Graceful Degradation | PASS | Service contracts define `available` flags and "n/a" display |
| VII. Small Units | PASS | Service/UI split; per-file responsibility; 200-line guideline |
| VIII. Honest Verification | PASS | quickstart.md lists observable validation steps for each SC |
| IX. Blocked Rule | PASS | Option B fallback path documented |

Gate passes. Ready for `/speckit.tasks` (Phase 2 — task generation and implementation).
