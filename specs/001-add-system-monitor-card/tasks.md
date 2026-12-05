# Tasks: System Monitor Card

**Input**: Design documents from `/specs/001-add-system-monitor-card/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

**Format**: `[ID] [P?] [Story] Description` — one task = one file or one small verifiable change, with exact file path.

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [x] T001 Create plugin directory structure at `~/.config/omarchy/plugins/hwcard.system-monitor/{services,ui,theme}`
- [x] T002 Create `~/.config/omarchy/plugins/hwcard.system-monitor/manifest.json` declaring kind `bar-widget` with entry point `BarWidget.qml`
- [x] T036 [P] Create `~/.config/omarchy/plugins/hwcard.system-monitor/services/qmldir` declaring `CpuMemService`, `NetworkService`, `DiskService`, `GpuService`, `TopProcessesService` as singletons
- [x] T037 [P] Create `~/.config/omarchy/plugins/hwcard.system-monitor/ui/qmldir` declaring `UsageBar`, `Sparkline`, `StatRow`, `Card`, `ProcessList` as singletons/types
- [x] T038 [P] Create `~/.config/omarchy/plugins/hwcard.system-monitor/theme/qmldir` declaring `ThemeAdapter` as a singleton

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

- [x] T003 [P] Create `~/.config/omarchy/plugins/hwcard.system-monitor/theme/ThemeAdapter.qml` — QML singleton binding to `Commons.Color.*` and `Commons.Style.cornerRadius`, exposing UI-facing tokens (foreground, background, accent, urgent, muted, cornerRadius, fontFamily, fontSizeBody, fontSizeCaption, spacingSm, spacingMd, spacingLg). Includes clearly marked FALLBACK palette with one-time warning log when theme data unreadable. No hardcoded colors/corner radii except the FALLBACK block.
- [x] T004 [P] Create `~/.config/omarchy/plugins/hwcard.system-monitor/tests/test-harness.qml` — throwaway Quickshell test harness that loads a single component in isolation (e.g., ThemeAdapter or UsageBar) with mock theme values, verifying QML bindings resolve without the full shell.
- [x] T005 [P] Create `~/.config/omarchy/plugins/hwcard.system-monitor/tests/log-capture.js` — log-capture helper that intercepts Quickshell `console.warn`/`console.error` output for tests, recording messages so graceful-degradation behavior (no repeating errors) can be asserted.
- [x] T006 Create `~/.config/omarchy/plugins/hwcard.system-monitor/services/CpuMemService.qml` — QML singleton reading CPU from `/proc/stat` delta and RAM/swap from `/proc/meminfo` via FileView; exposes `cpuPercent`, `cpuHistory`, `ramUsed`, `ramTotal`, `ramPercent`, `ramHistory`, `swapUsed`, `swapTotal`, `swapPercent`, `available`, `error`. Every 2 s cadence. Cites `data-model.md CpuMemMetric`.
- [x] T007 Create `~/.config/omarchy/plugins/hwcard.system-monitor/services/NetworkService.qml` — QML singleton reading network rates from `/proc/net/dev` for the default-route interface via FileView; auto-detects interface when default route changes; exposes `networkInterface`, `downloadBps`, `uploadBps`, `downloadDisplay`, `uploadDisplay`, `downloadHistory`, `uploadHistory`, `available`, `error`. Every 2 s. Cites `data-model.md NetworkMetric`.
- [x] T008 Create `~/.config/omarchy/plugins/hwcard.system-monitor/services/DiskService.qml` — QML singleton spawning `df -B1 /` every 5 s; exposes `used`, `total`, `availableBytes`, `percent`, `readWriteRate`, `available`, `error`. No overlapping runs. Cites `data-model.md DiskMetric`.
- [x] T009 Create `~/.config/omarchy/plugins/hwcard.system-monitor/services/GpuService.qml` — QML singleton running ONE long-lived `nvidia-smi --query-gpu=... -lms 2000` process parsed with SplitParser; exposes `name`, `utilization`, `vramUsed`, `vramTotal`, `vramPercent`, `temperature`, `available`, `error`. Hides GPU section (available=false) when nvidia-smi missing. Never respawns per sample. Cites `data-model.md GpuMetric`.
- [x] T010 Create `~/.config/omarchy/plugins/hwcard.system-monitor/services/TopProcessesService.qml` — QML singleton running `ps -eo pid,comm,%cpu,%mem --sort=-%cpu` every 3 s (top 5); excludes monitor's own process and data-collection commands; exposes `processes`, `sortBy`, `available`, `error`. No overlapping runs. Cites `data-model.md ProcessMetric`.

**Checkpoint**: Foundation ready — all services and theme adapter complete. User story implementation can now begin.

## Phase 3: User Story 1 - Open card and view core metrics (Priority: P1) 🎯 MVP

**Goal**: Open the card and see current CPU usage (percent + history graph), RAM usage (used/total, percent, swap), and network throughput (download/upload rates + history); close with Escape or the same action.

**Independent Test**: Open the card and verify CPU, RAM, swap, and network values are present and current; close via Escape and the toggle action.

### Implementation for User Story 1

- [x] T011 [P] [US1] Create `~/.config/omarchy/plugins/hwcard.system-monitor/ui/UsageBar.qml` — severity-colored usage bar (<60 muted / 60-85 accent / >85 urgent) binding colors to ThemeAdapter; no hardcoded colors. Cites `data-model.md` severity thresholds.
- [x] T012 [P] [US1] Create `~/.config/omarchy/plugins/hwcard.system-monitor/ui/Sparkline.qml` — 60-point history graph binding to a metric's history array; monospace font not applicable (graph).
- [x] T013 [P] [US1] Create `~/.config/omarchy/plugins/hwcard.system-monitor/ui/StatRow.qml` — one metric row: label, monospace value (ThemeAdapter.fontFamily), usage bar; no hardcoded colors/radii.
- [x] T014 [P] [US1] Create `~/.config/omarchy/plugins/hwcard.system-monitor/ui/Card.qml` — root card layout binding cornerRadius to ThemeAdapter, corner radius from Hyprland rounding; composes StatRow + Sparkline for CPU/RAM/swap/network; no reserved screen space when closed.
- [x] T015 [US1] Create `~/.config/omarchy/plugins/hwcard.system-monitor/BarWidget.qml` — bar widget toggle button; click opens/closes Panel; moduleName = `hwcard.system-monitor`; does not edit user keybinding files.
- [x] T016 [US1] Create `~/.config/omarchy/plugins/hwcard.system-monitor/Panel.qml` — floating panel card on focused monitor; PanelWindow from qs.Ui; dismissible with Escape and click outside; binds colors/radius to ThemeAdapter.
- [x] T017 [US1] Wire CpuMemService + NetworkService into Card.qml so values refresh every 2 s; no overlapping service runs.
- [x] T018 [US1] Validation task: run `omarchy plugin enable hwcard.system-monitor`, open card, verify CPU/RAM/swap/network values current; close via Escape and toggle; record observed result per quickstart.md SC-1/SC-4.

**Checkpoint**: User Story 1 independently functional — core metrics visible, card opens/closes.


**Goal**: See GPU usage for GTX 1650 (utilization percent, VRAM used/total, temperature) and disk usage for root filesystem (used/total, percent).

**Independent Test**: Open card and verify GPU utilization, VRAM used/total, GPU temperature in Celsius, root filesystem used/total and percent are displayed.

### Implementation for User Story 2

- [x] T019 [P] [US2] Add GPU stat rows to `~/.config/omarchy/plugins/hwcard.system-monitor/ui/Card.qml` — utilization, VRAM used/total, temperature (Celsius), bound to GpuService; hides section when `available=false`. Cites `data-model.md GpuMetric`.
- [x] T020 [P] [US2] Add disk stat rows to `~/.config/omarchy/plugins/hwcard.system-monitor/ui/Card.qml` — root filesystem used/total and percent, bound to DiskService.
- [x] T021 [US2] Validation task: open card on machine with GTX 1650; verify GPU utilization, VRAM, temperature in Celsius, disk used/total/percent match `nvidia-smi` and `df -B1 /` within 5%; record observed result per quickstart.md SC-4.

**Checkpoint**: User Story 2 independently functional — GPU and disk metrics visible.


## Phase 5: User Story 3 - View and sort top processes (Priority: P3)

**Goal**: See top 5 processes with name, CPU percent, memory percent; switch sort between CPU and memory. Excludes monitor's own process and data-collection commands.

**Independent Test**: Open card, verify 5 processes listed with name/CPU/memory; toggle sort; confirm order changes.

### Implementation for User Story 3

- [x] T022 [P] [US3] Create `~/.config/omarchy/plugins/hwcard.system-monitor/ui/ProcessList.qml` — top 5 process list with name (truncated for very long names), CPU percent, memory percent; sort toggle between CPU and memory; excludes monitor's own process and data-collection commands. Monospace font for numbers.
- [x] T023 [US3] Wire TopProcessesService into Card.qml / ProcessList.qml; refresh every 3 s; no overlapping runs.
- [x] T024 [US3] Validation task: open card; verify top 5 processes displayed; switch sort between CPU and memory and confirm reordering; record observed result per quickstart.md.

**Checkpoint**: User Story 3 independently functional — top processes visible and sortable.


## Phase 6: User Story 4 - Card adapts to theme and rounding (Priority: P4)

**Goal**: Card colors and corner radius change to match theme/rounding within 2 seconds without restart; card appears on focused monitor only.

**Independent Test**: Switch themes (light↔dark) and change rounding 0→12; verify colors and corners update within 2 seconds.

### Implementation for User Story 4

- [x] T025 [P] [US4] Confirm Panel.qml anchors card to focused monitor only; no screen-space reservation when closed (already implemented in T016).
- [x] T026 [P] [US4] Verify all UI components bind colors/cornerRadius to ThemeAdapter (no hardcoded literals) across Card.qml, StatRow.qml, UsageBar.qml, Sparkline.qml, ProcessList.qml — Constitution Principle I.

### Explicit validation tasks (required by plan)

- [x] T027 [P] [US4] Theme-switch test (light + dark): switch Omarchy theme to light, then dark; record that card colors update within 2 seconds in both directions without restart; observe and record result per quickstart.md SC-2.
- [x] T028 [P] [US4] Rounding-change test: set Hyprland `decoration:rounding` to 0, reload; set to 12, reload; record card corners update within 2 seconds per quickstart.md SC-3.
- [x] T029 [P] [US4] Idle CPU measurement: open card, leave idle, measure Quickshell process CPU via `top`; record < 1.5% of one core while open and near zero while closed per quickstart.md SC-1.
- [x] T030 [P] [US4] GPU-absent degradation test: simulate/observe missing `nvidia-smi`; verify GPU section hidden, no repeating errors in shell log per quickstart.md SC-5 / Constitution Principle VI.

**Checkpoint**: User Story 4 independently functional — theme/rounding updates < 2 s; all validation tests recorded.


## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories; final validation.

- [x] T031 [P] Create `~/.config/omarchy/plugins/hwcard.system-monitor/README.md` — plugin description, install steps, toggle usage (clickable bar widget or IPC command line to add; do not edit user keybinding files), placement preference (native bar panel vs floating fallback), units (Celsius, auto-scaled B/s/KB/s/MB/s), degradation behavior.
- [x] T032 [P] QML file size audit — verify every QML file under 200 lines, one responsibility each (Constitution Principle VII).
- [x] T033 [P] No-hardcoded-colors audit — grep UI files for literal color strings and corner-radius literals outside ThemeAdapter.qml FALLBACK block (Constitution Principle I).
- [x] T034 [P] Host-respect audit — confirm no task edits any file under `~/.local/share/omarchy`, system packages, or existing user configs (Constitution Principle III).
- [x] T035 Run full quickstart.md validation (SC-1 through SC-5) and record all observed results (Constitution Principle VIII).

**Checkpoint**: All stories complete; plugin ready for use.

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — can start immediately.
- **Phase 2 (Foundational)**: Depends on Phase 1 — BLOCKS all user stories.
- **Phases 3-6 (User Stories)**: All depend on Phase 2 completion. Stories can proceed in priority order (P1→P2→P3→P4) or in parallel if staffed; each independently testable.
- **Phase 7 (Polish)**: Depends on all desired user stories being complete.

### User Story Dependencies

- **US1 (P1)**: After Foundational. No dependencies on other stories. MVP scope.
- **US2 (P2)**: After Foundational. May integrate with US1 services but independently testable.
- **US3 (P3)**: After Foundational. May integrate with US1/US2 but independently testable.
- **US4 (P4)**: After Foundational. Depends on ThemeAdapter (T003) being complete.

### Within Each User Story

- Services before UI components that consume them.
- Core implementation before validation task.
- Story complete before moving to next priority.

### Parallel Opportunities

```bash
# Phase 1 Setup + Phase 2 Foundational tasks (different files, no dependencies):
Task: "Create plugin directory structure" (T001)
Task: "Create manifest.json" (T002)
Task: "Create services/qmldir" (T036)
Task: "Create ui/qmldir" (T037)
Task: "Create theme/qmldir" (T038)
Task: "Create ThemeAdapter.qml" (T003)
Task: "Create test-harness.qml" (T004)
Task: "Create log-capture.js" (T005)
Task: "Create CpuMemService.qml" (T006)
Task: "Create NetworkService.qml" (T007)
Task: "Create DiskService.qml" (T008)
Task: "Create GpuService.qml" (T009)
Task: "Create TopProcessesService.qml" (T010)

# US1 UI components (different files):
Task: "Create UsageBar.qml" (T011)
Task: "Create Sparkline.qml" (T012)
Task: "Create StatRow.qml" (T013)
Task: "Create Card.qml" (T014)

# Explicit validation tasks (all independent observations):
Task: "Theme-switch test light+dark" (T027)
Task: "Rounding-change test" (T028)
Task: "Idle CPU measurement" (T029)
Task: "GPU-absent degradation test" (T030)
```

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001–T002)
2. Complete Phase 2: Foundational (T003–T010) — CRITICAL, blocks all stories
3. Complete Phase 3: User Story 1 (T011–T018)
4. **STOP and VALIDATE**: Test User Story 1 independently per quickstart.md SC-1/SC-4
5. Deploy/demo if ready (MVP!)

### Incremental Delivery

1. Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Add User Story 4 → Test independently → Deploy/Demo
6. Each story adds value without breaking previous stories

## Notes

- [P] tasks = different files, no dependencies; can run in parallel.
- [Story] label maps task to specific user story for traceability (US1–US4).
- Setup and Foundational phases carry NO story label.
- Polish phase carries NO story label.
- Each user story ends with a validation task that runs the relevant command from quickstart.md and records the observed result.
- No task edits an Omarchy-owned file (Constitution Principle III); all files live under `~/.config/omarchy/plugins/hwcard.system-monitor/`.
- Commit after each task or logical group; stop at any checkpoint to validate story independently.

