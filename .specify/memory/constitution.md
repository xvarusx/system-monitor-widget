<!-- Sync Impact Report (temporary scratch — remove before commit)
- Version change: (new document) → 1.0.0
- Modified principles: none (initial adoption)
- Added sections: Core Principles (9 principles), Governance
- Removed sections: SECTION_2, SECTION_3 (template placeholders, no project content)
- Follow-up TODOs: none
-->

# hwcard Constitution

## Core Principles

### I. Theme Fidelity
No hardcoded colors or corner radii in UI code. Colors and rounding come
from the Omarchy host (its Color/Style singletons if available, otherwise
the active theme's colors.toml and Hyprland's rounding). The only
exception is one clearly marked FALLBACK palette used when theme data is
unreadable, and it must log a warning.

Rationale: keeps the widget visually consistent with the host desktop so
it never looks out of place, and makes the fallback explicit and
auditable.

### II. Live Updates
Theme or rounding changes must show in the widget within 2 seconds, with
no restart or logout required.

Rationale: users expect the widget to track the live desktop theme
immediately.

### III. Host Respect
Never edit anything owned by Omarchy (~/.local/share/omarchy, system
packages, existing user configs). Only create files inside this project
and the plugin/config directory the plan names. Never overwrite an
existing user config without a backup.

Rationale: protects the user's host system from accidental modification
by the widget.

### IV. Verify, Don't Assume
Before using any Quickshell, Omarchy, or Hyprland API, file path, or
command output format, confirm it exists on this machine (grep installed
QML modules, read installed docs, run the command). No invented APIs.
Record findings in research.md.

Rationale: prevents failures caused by APIs or paths that do not exist on
the actual target machine.

### V. Performance Budget
Idle cost under 1.5% of one CPU core. Prefer event-driven or file-based
sources (/proc, /sys via FileView) over spawning processes. No process
spawned more often than every 2 seconds. Prefer one long-lived streaming
process over repeated spawns. Never start a new run of a process while
the previous is still running.

Rationale: keeps the widget cheap enough to run constantly on a desktop
without draining battery or CPU.

### VI. Graceful Degradation
Any missing data source (GPU tool, sensor, interface) hides its section
or shows "n/a". It never crashes the widget and never logs repeating
errors.

Rationale: the widget must stay up even when parts of the host lack a
given sensor or tool.

### VII. Small Units
QML files under 200 lines, one responsibility each. Services are
separate from UI components.

Rationale: keeps the widget readable, testable, and easy to maintain.

### VIII. Honest Verification
Nothing is reported working unless it was run and the result observed.
Failures and deviations are recorded, not hidden.

Rationale: ensures the documented state matches reality and prevents
false confidence.

### IX. Blocked Rule
After 3 failed attempts at one problem, write down what was tried,
choose the simplest fallback, and continue.

Rationale: prevents getting stuck on hard problems and keeps progress
moving.

## Governance
The constitution supersedes all other project practices. Amendments
require updating this file with a version bump and date. Amendments go
through: propose change, update principle text, bump version per the
versioning policy below, record the ratification/amendment date.

Versioning policy: MAJOR for backward-incompatible governance or
principle removals/redefinitions; MINOR for a new principle or materially
expanded guidance; PATCH for clarifications, wording, or typo fixes.

Compliance review: every change to source or config is checked against
the principles before merge; deviations are recorded, not hidden.

**Version**: 1.0.0 | **Ratified**: 2026-12-05 | **Last Amended**: 2026-12-05
