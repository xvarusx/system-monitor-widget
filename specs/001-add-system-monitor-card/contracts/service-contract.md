# Service Contract: System Monitor Card

**Feature**: System Monitor Card
**Date**: 2026-12-05
**Purpose**: Defines the read-only property interface each service singleton exposes to the UI. The UI binds to these properties; the service owns polling, parsing, and error handling.

## Contract Principles

- Each service is a QML singleton (`pragma Singleton`) in `services/`.
- Services expose only properties (no methods the UI must call). The UI binds; the service pushes.
- Every service has an `available` boolean and an `error` string. When `available` is false, the UI hides the section or shows "n/a" (Constitution Principle VI). Errors are logged once, never repeatedly (Principle VI).
- No service spawns a process more often than every 2 s. No overlapping process runs. GPU uses one long-lived streaming process (Constitution Principle V).
- UI never reads data sources directly; it only binds to service properties.

## CpuMemService

**File**: `services/CpuMemService.qml`
**Exposes**: `CpuMemMetric` (see data-model.md)

| Property | Type | Unit | Updated |
|----------|------|------|---------|
| cpuPercent | real | % | every 2 s |
| cpuHistory | real[] | % | every 2 s (ring buffer, 60) |
| ramUsed | integer | bytes | every 2 s |
| ramTotal | integer | bytes | every 2 s |
| ramPercent | real | % | every 2 s |
| ramHistory | real[] | % | every 2 s (ring buffer, 60) |
| swapUsed | integer | bytes | every 2 s |
| swapTotal | integer | bytes | every 2 s |
| swapPercent | real | % | every 2 s |
| available | bool | — | every 2 s |
| error | string | — | on error only |

**Data source**: `/proc/stat` (CPU delta), `/proc/meminfo` (RAM/Swap). File-based via `FileView`; no process spawn.

## NetworkService

**File**: `services/NetworkService.qml`
**Exposes**: `NetworkMetric` (see data-model.md)

| Property | Type | Unit | Updated |
|----------|------|------|---------|
| interface | string | — | on route change |
| downloadBps | real | bytes/s | every 2 s |
| uploadBps | real | bytes/s | every 2 s |
| downloadDisplay | string | — | every 2 s |
| uploadDisplay | string | — | every 2 s |
| downloadHistory | real[] | bytes/s | every 2 s (ring buffer, 60) |
| uploadHistory | real[] | bytes/s | every 2 s (ring buffer, 60) |
| available | bool | — | every 2 s |
| error | string | — | on error only |

**Data source**: `/proc/net/dev` for the default-route interface. Interface re-detected when `ip route show default` changes (checked on a 5 s cadence; no process spawn for rate data). File-based via `FileView`.

## DiskService

**File**: `services/DiskService.qml`
**Exposes**: `DiskMetric` (see data-model.md)

| Property | Type | Unit | Updated |
|----------|------|------|---------|
| used | integer | bytes | every 5 s |
| total | integer | bytes | every 5 s |
| available | integer | bytes | every 5 s |
| percent | real | % | every 5 s |
| readWriteRate | real | bytes/s | every 5 s (0 in v1; nice-to-have) |
| available | bool | — | every 5 s |
| error | string | — | on error only |

**Data source**: `df -B1 /` (process spawn, every 5 s). Single `df` process per sample; no overlapping runs.

## GpuService

**File**: `services/GpuService.qml`
**Exposes**: `GpuMetric` (see data-model.md)

| Property | Type | Unit | Updated |
|----------|------|------|---------|
| name | string | — | on startup |
| utilization | real | % | every 2 s (stream) |
| vramUsed | integer | bytes | every 2 s (stream) |
| vramTotal | integer | bytes | every 2 s (stream) |
| vramPercent | real | % | every 2 s (stream) |
| temperature | integer | °C | every 2 s (stream) |
| available | bool | — | every 2 s |
| error | string | — | on error only |

**Data source**: ONE long-lived `nvidia-smi --query-gpu=name,utilization.gpu,memory.used,memory.total,temperature.gpu --format=csv,noheader,nounits -lms 2000`, parsed with `SplitParser` on newline. Never respawned per sample. If `nvidia-smi` is missing or the process exits, `available = false` and the UI hides the GPU section (Principle VI).

## TopProcessesService

**File**: `services/TopProcessesService.qml`
**Exposes**: `ProcessMetric` (see data-model.md)

| Property | Type | Unit | Updated |
|----------|------|------|---------|
| processes | object[] | — | every 3 s |
| sortBy | string | — | on UI toggle ("cpu" \| "mem") |
| available | bool | — | every 3 s |
| error | string | — | on error only |

**Data source**: `ps -eo pid,comm,%cpu,%mem --sort=-%cpu` (top 5, every 3 s). Single `ps` process per sample; no overlapping runs. Excludes the monitor's own process and data-collection commands.

## Error Handling Contract

| Condition | Service Behavior | UI Behavior |
|-----------|-----------------|-------------|
| Data source temporarily unreadable | `available = false`; `error` set once; retry on next cadence | Hide section or show "n/a"; no repeating error log |
| Process spawn fails | `available = false`; `error` set once | Same as above |
| `nvidia-smi` missing | `available = false` at startup; never retries spawn | Hide GPU section |
| Default route changes | Re-detect interface; continue streaming | Update interface label; no interruption |
| Parse failure | `available = false`; `error` set once | Show "n/a"; no repeating error log |

## Non-Contract Items (out of scope)

- No persistence across restarts (history is in-memory only)
- No per-core graphs
- No alerts or notifications
- No remote machines
- No editing of system settings or user keybinding files
