# Data Model: System Monitor Card

**Feature**: System Monitor Card
**Date**: 2026-12-05
**Source**: research.md (all data sources verified against this machine)

## Design Principle

Each metric is a service singleton exposing a read-only QML property object. The UI binds to these properties; the service owns polling/parsing. History is a fixed ring buffer of 60 points (one per 2-second sample ≈ 2 minutes of history). Every metric has an `available` boolean; when `false`, the UI hides the section or shows "n/a" (Constitution Principle VI).

## Common Metric Base

All metrics share this shape:

| Field | Type | Unit | Description |
|-------|------|------|-------------|
| available | bool | — | True when the data source is readable and the value is current |
| error | string | — | Last error message (cleared on successful read; never repeated per Principle VI) |

## CpuMemMetric

**Source**: `/proc/stat` (CPU), `/proc/meminfo` (RAM/Swap)
**Cadence**: every 2 s
**History length**: 60 points

| Field | Type | Unit | Description |
|-------|------|------|-------------|
| cpuPercent | real | % (0–100, may exceed 100 on multi-core) | Instantaneous CPU utilization |
| cpuHistory | real[] | % | Ring buffer of 60 cpuPercent samples |
| ramUsed | integer | bytes | RAM used (MemTotal − MemAvailable) |
| ramTotal | integer | bytes | RAM total (MemTotal) |
| ramPercent | real | % (0–100) | RAM used / RAM total |
| ramHistory | real[] | % | Ring buffer of 60 ramPercent samples |
| swapUsed | integer | bytes | Swap used (SwapTotal − SwapFree) |
| swapTotal | integer | bytes | Swap total (SwapTotal) |
| swapPercent | real | % (0–100) | Swap used / Swap total (0 if SwapTotal = 0) |

**Validation rule**: ramUsed ≤ ramTotal; swapUsed ≤ swapTotal; cpuPercent ≥ 0.

## NetworkMetric

**Source**: `/proc/net/dev` for the default-route interface
**Cadence**: every 2 s
**History length**: 60 points (download and upload)

| Field | Type | Unit | Description |
|-------|------|------|-------------|
| interface | string | — | Detected interface name (e.g. "enp7s0") |
| downloadBps | real | bytes/s | Current download rate |
| uploadBps | real | bytes/s | Current upload rate |
| downloadDisplay | string | — | Auto-scaled: B/s (< 1024 B/s), KB/s (1024–1,048,575 B/s), or MB/s (≥ 1,048,576 B/s) |
| uploadDisplay | string | — | Auto-scaled: B/s (< 1024 B/s), KB/s (1024–1,048,575 B/s), or MB/s (≥ 1,048,576 B/s) |
| downloadHistory | real[] | bytes/s | Ring buffer of 60 downloadBps samples |
| uploadHistory | real[] | bytes/s | Ring buffer of 60 uploadBps samples |

**Validation rule**: downloadBps ≥ 0; uploadBps ≥ 0. If the default route changes, re-detect the interface (FR-006).

## DiskMetric

**Source**: `df -B1 /` (process spawn, every 5 s)
**Cadence**: every 5 s
**History length**: 60 points

| Field | Type | Unit | Description |
|-------|------|------|-------------|
| used | integer | bytes | Used space on root filesystem |
| total | integer | bytes | Total space on root filesystem |
| available | integer | bytes | Available space on root filesystem |
| percent | real | % (0–100) | Used / Total |
| readWriteRate | real | bytes/s | Optional nice-to-have (out of scope for v1; field present but 0) |

**Validation rule**: used ≤ total; available ≥ 0.

## GpuMetric

**Source**: `nvidia-smi --query-gpu=... -lms 2000` (one long-lived process, SplitParser)
**Cadence**: every 2 s (streaming)
**History length**: 60 points

| Field | Type | Unit | Description |
|-------|------|------|-------------|
| name | string | — | GPU name (e.g. "NVIDIA GeForce GTX 1650") |
| utilization | real | % (0–100) | GPU utilization |
| vramUsed | integer | bytes | VRAM used |
| vramTotal | integer | bytes | VRAM total (4096 MiB for GTX 1650) |
| vramPercent | real | % (0–100) | vramUsed / vramTotal |
| temperature | integer | °C | GPU temperature (Celsius, per FR-10) |
| available | bool | — | False if nvidia-smi missing → UI hides GPU section |

**Validation rule**: vramUsed ≤ vramTotal; temperature ≥ 0. If `nvidia-smi` is not installed or the process exits, available = false and the GPU section is hidden (graceful degradation, Principle VI).

## ProcessMetric

**Source**: `ps -eo pid,comm,%cpu,%mem --sort=-%cpu` (top 5, every 3 s)
**Cadence**: every 3 s
**History length**: N/A (snapshot, no history)

| Field | Type | Unit | Description |
|-------|------|------|-------------|
| processes | object[] | — | Top 5 processes (sorted by CPU or memory) |
| processes[].pid | integer | — | Process ID |
| processes[].name | string | — | Process command name (truncated for very long names) |
| processes[].cpuPercent | real | % (0–N on multi-core) | CPU percent |
| processes[].memPercent | real | % (0–100) | Memory percent |
| sortBy | string | — | "cpu" or "mem" |

**Validation rule**: Excludes the monitor's own process and data-collection commands (FR-011). Processes with >100% CPU on multi-core are valid (not clamped).

## Theme Metric (theme adapter output)

**Source**: `Commons.Color` and `Commons.Style` singletons (QML bindings, event-driven)
**Cadence**: immediate on theme/rounding change (< 2 s)

| Field | Type | Unit | Description |
|-------|------|------|-------------|
| foreground | color | — | Text color |
| background | color | — | Surface background |
| accent | color | — | Active/highlight color |
| urgent | color | — | Over-85% severity color |
| muted | color | — | Under-60% severity color |
| cornerRadius | integer | px | Corner radius from Hyprland decoration:rounding |
| fontFamily | string | — | "monospace" (FR-004) |
| barColor | color | — | Bar surface background |
| barText | color | — | Bar surface text |
| barActive | color | — | Bar surface active color |

## Severity Thresholds (shared by all usage bars)

| Range | Severity | Color source |
|-------|----------|--------------|
| < 60% | low | muted (or theme-derived low color) |
| 60–85% | medium | accent (or theme-derived medium color) |
| > 85% | high | urgent (or theme-derived high color) |

## History Ring Buffer

All time-series metrics (cpu, ram, download, upload, gpu utilization, vram percent) maintain a fixed-length ring buffer of 60 samples. When full, the oldest sample is overwritten. No persistence across restarts (out of scope).

## Units Summary

| Quantity | Unit | Display format |
|----------|------|----------------|
| CPU percent | % | "7%" |
| RAM used/total | bytes | "4.2 GB / 15.5 GB" |
| RAM percent | % | "27%" |
| Swap used/total | bytes | "0 B / 15.5 GB" |
| Swap percent | % | "0%" |
| Network rate | bytes/s | auto-scaled: "1.2 KB/s", "45 MB/s" |
| Disk used/total | bytes | "177 GB / 253 GB" |
| Disk percent | % | "71%" |
| GPU utilization | % | "7%" |
| VRAM used/total | bytes | "827 MB / 4096 MB" |
| GPU temperature | °C | "46 °C" |
| Process CPU/memory | % | "3.2%", "1.1%" |
| Corner radius | px | "8" |
