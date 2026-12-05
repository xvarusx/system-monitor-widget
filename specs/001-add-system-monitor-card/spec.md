# Feature Specification: System Monitor Card

**Feature Branch**: `[001-add-system-monitor-card]`

**Created**: 2026-12-05

**Status**: Draft

**Input**: User description: "Build a "System Monitor" card for the Omarchy 4 desktop that shows live hardware usage at a glance and looks native to whichever Omarchy theme is active.

Context: the user runs Omarchy 4 on a machine with an NVIDIA GeForce GTX 1650 (4 GB VRAM). Quickshell is the desktop shell.

User stories (prioritized, each independently testable):
- P1: As a user, I open the card with one action and see current CPU usage (percent plus short history graph), RAM usage (used/total, percent, swap), and network throughput (download and upload rates plus history), then close it again with Escape or the same action.
- P2: As a user, I see GPU usage for my GTX 1650 (utilization percent, VRAM used/total, temperature) and disk usage for the root filesystem (used/total, percent).
- P3: As a user, I see the top 5 processes with name, CPU percent, and memory percent, and can switch the sort between CPU and memory.
- P4: As a user, when I switch the Omarchy theme or change the corner rounding, the card's colors and corner radius change to match within 2 seconds without restarting anything.

Functional requirements:
- FR-1: Values refresh at least every 2 seconds (top processes may refresh every 3 seconds).
- FR-2: Usage bars change severity color at under 60 percent, 60 to 85 percent, and over 85 percent, using theme-derived colors.
- FR-3: Numbers use a monospace font so widths do not jitter.
- FR-4: The card never reserves screen space and does not steal focus from other windows except while open for the close shortcut.
- FR-5: Network interface is detected automatically and re-detected when the default route changes.
- FR-6: Any unavailable metric is hidden or shown as "n/a". It never crashes the widget and never logs repeating errors.
- FR-7: The card is dismissible with Escape and by clicking outside it.

Success criteria (measurable):
- SC-1: Idle CPU use of the widget is below 1.5 percent of one core while open and below 0.1 percent of one core while closed.
- SC-2: Theme switch is reflected in under 2 seconds in 100 percent of tested themes, including at least one light and one dark theme.
- SC-3: Changing rounding from 0 to 12 is reflected in under 2 seconds.
- SC-4: Displayed CPU, RAM, disk, and network values are within 5 percent of `top`, `free`, `df`, and a known download.
- SC-5: Zero repeated error messages in the shell log during 5 minutes of use.

Edge cases: no network connection, VPN or interface change mid-session, multi-monitor setups, NVIDIA driver not loaded, theme files temporarily missing during a theme switch, very long process names, a process using over 100 percent CPU on multi-core.

Out of scope: per-core graphs, historical persistence across restarts, alerts or notifications, remote machines, editing system settings."

## Clarifications

### Session 2026-12-05

- Q: Where should the card appear — native Omarchy bar panel or floating overlay? → A: Prefer native Omarchy bar panel if the host supports it; otherwise a floating top-right layer-shell window with 16 px margins, shown on the focused monitor only. The plan decides after reading the host docs.
- Q: How is the card opened and closed? → A: A clickable bar widget if the plugin route works; otherwise an IPC command the user can bind. Do not edit the user's keybinding files; only document the line to add.
- Q: Which filesystems are monitored for disk usage? → A: Root filesystem only; optional read/write rate is nice-to-have.
- Q: Which GPU is monitored and what happens if tooling is missing? → A: NVIDIA only (GTX 1650). If nvidia-smi is missing, hide the GPU section.
- Q: What units are used for temperature and network rates? → A: Temperature in Celsius. Rate units auto-scale B/s, KB/s, MB/s.
- Q: Which processes are excluded from the top list? → A: Exclude the monitor's own process and the commands used to collect data.
- Q: Is hostname/uptime shown in a header? → A: Nice-to-have header, lowest priority.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Open card and view core metrics (Priority: P1)

User opens the card with a single action and sees current CPU usage (percent plus short history graph), RAM usage (used/total, percent, swap), and network throughput (download and upload rates plus history), then closes it again with Escape or the same action.

**Why this priority**: Core metrics are the primary reason the card exists; without them the widget delivers no value.

**Independent Test**: Can be fully tested by opening the card and verifying CPU, RAM, swap, and network values are present and current, then closing via Escape and the toggle action.

**Acceptance Scenarios**:

1. **Given** the card is closed, **When** the user performs the open action, **Then** the card appears showing CPU usage percent, RAM used/total and percent, swap, and network download/upload rates auto-scaled in B/s, KB/s, or MB/s.
2. **Given** the card is open, **When** the user presses Escape or performs the open action again, **Then** the card closes.

---

### User Story 2 - View GPU and disk usage (Priority: P2)

User sees GPU usage for the GTX 1650 (utilization percent, VRAM used/total, temperature in Celsius) and disk usage for the root filesystem (used/total, percent).

**Why this priority**: Hardware-specific metrics for the user's actual machine (NVIDIA GPU, root disk) are the second most important information after core system metrics.

**Independent Test**: Can be fully tested by opening the card and verifying GPU utilization, VRAM used/total, GPU temperature in Celsius, and root filesystem used/total and percent are displayed.

**Acceptance Scenarios**:

1. **Given** the card is open, **Then** GPU utilization percent, VRAM used/total, GPU temperature in Celsius, root filesystem used/total and percent are visible.

---

### User Story 3 - View and sort top processes (Priority: P3)

User sees the top 5 processes with name, CPU percent, and memory percent (excluding the monitor's own process and data-collection commands), and can switch the sort between CPU and memory.

**Why this priority**: Process-level detail helps identify what is consuming resources, but is secondary to system-wide metrics.

**Independent Test**: Can be fully tested by opening the card, verifying 5 processes are listed with name/CPU/memory (excluding the monitor and collectors), toggling the sort, and confirming the order changes.

**Acceptance Scenarios**:

1. **Given** the card is open, **Then** the top 5 processes are listed with name, CPU percent, and memory percent, excluding the monitor's own process and data-collection commands.
2. **Given** processes are sorted by CPU, **When** the user switches the sort to memory, **Then** the list is reordered by memory percent.

---

### User Story 4 - Card adapts to theme and rounding (Priority: P4)

When the user switches the Omarchy theme or changes the corner rounding, the card's colors and corner radius change to match within 2 seconds without restarting anything. The card appears on the focused monitor only.

**Why this priority**: The card must look native to whichever theme is active; a static look would break visual consistency with the desktop.

**Independent Test**: Can be fully tested by switching themes and adjusting rounding, then verifying colors and corner radius update within 2 seconds without restart on the focused monitor.

**Acceptance Scenarios**:

1. **Given** the card is open on a dark theme, **When** the user switches to a light theme, **Then** the card's colors update to match the light theme within 2 seconds.
2. **Given** the card has 0 corner rounding, **When** the user changes rounding to 12, **Then** the card's corners round to 12 within 2 seconds.

---

## Edge Cases

- No network connection is available
- VPN or network interface change mid-session
- Multi-monitor setups (card appears on the focused monitor only)
- NVIDIA driver not loaded / nvidia-smi missing (GPU section hidden)
- Theme files temporarily missing during a theme switch
- Very long process names in the process list
- A process using over 100 percent CPU on multi-core
- Monitor's own process and data-collection commands excluded from the process list
- Placement fallback to floating top-right layer-shell window if the Omarchy bar panel is unsupported

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST refresh hardware usage values at least every 2 seconds
- **FR-002**: System MUST refresh the top processes list every 3 seconds
- **FR-003**: System MUST change usage bar severity color at under 60 percent, 60 to 85 percent, and over 85 percent, using theme-derived colors
- **FR-004**: System MUST display all numbers in a monospace font so widths do not jitter
- **FR-005**: System MUST never reserve screen space when closed, MUST NOT steal focus from other windows except while open for the close shortcut, and MUST appear on the focused monitor only
- **FR-006**: System MUST automatically detect the network interface and re-detect it when the default route changes
- **FR-007**: System MUST hide any unavailable metric or show "n/a" without errors, including hiding the GPU section when nvidia-smi is missing
- **FR-008**: System MUST dismiss the card with Escape and by clicking outside it
- **FR-009**: System MUST display disk usage for the root filesystem only (used/total, percent); optional read/write rate is nice-to-have
- **FR-010**: System MUST display temperature in Celsius and network rates auto-scaled in B/s, KB/s, or MB/s (under 1024 B/s shows as B/s; 1024–1,048,575 B/s as KB/s; 1,048,576 B/s and above as MB/s)
- **FR-011**: System MUST exclude the monitor's own process and the data-collection commands from the top process list

### Key Entities *(include if feature involves data)*

- **Card**: the hardware-usage widget, displayed either as a native Omarchy bar panel (preferred) or a floating top-right layer-shell window (fallback)
- **Metric**: a single hardware reading such as CPU percent, RAM used/total, GPU temperature, or network rate
- **Usage bar**: a visual indicator whose color changes by severity level
- **Process entry**: a listed process with name, CPU percent, and memory percent
- **Theme**: the active Omarchy theme providing colors and corner rounding

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Idle CPU use of the widget is below 1.5 percent of one core while open and below 0.1 percent of one core while closed
- **SC-002**: Theme switch is reflected in under 2 seconds in 100 percent of tested themes, including at least one light and one dark theme
- **SC-003**: Changing rounding from 0 to 12 is reflected in under 2 seconds
- **SC-004**: Displayed CPU, RAM, disk, and network values are within 5 percent of top, free, df, and a known download
- **SC-005**: Zero repeated error messages in the shell log during 5 minutes of use

## Assumptions

- The card is opened via a single toggle action: a clickable bar widget if the plugin route works, otherwise an IPC command the user can bind
- The user's keybinding files are not edited; only the IPC command line to add is documented
- Placement prefers a native Omarchy bar panel if the host supports it; otherwise a floating top-right layer-shell window with 16 px margins on the focused monitor
- Disk monitoring covers the root filesystem only; optional read/write rate is nice-to-have
- Hostname/uptime header is nice-to-have, lowest priority
- The card appears without reserving screen space
- Omarchy theme data (colors and corner rounding) is readable from the host
- Hardware sensors and reporting tools are available on the host machine
- Network interface detection is based on the system default route
