# Theme Adapter Contract: System Monitor Card

**Feature**: System Monitor Card
**Date**: 2026-12-05
**Purpose**: Defines the theme adapter's token list — the UI-facing properties that adapt `Commons.Color` and `Commons.Style` singleton values. The UI binds to `ThemeAdapter` only; it never reads `colors.toml` or runs `hyprctl` directly (Constitution Principles I and IV).

## Adapter

**File**: `theme/ThemeAdapter.qml`
**Type**: QML singleton (`pragma Singleton`)
**Imports**: `qs.Commons` (→ `Commons.Color`, `Commons.Style`)

## Exposed Properties

| Property | Type | Source | Description |
|----------|------|--------|-------------|
| foreground | color | `Commons.Color.foreground` | Primary text color |
| background | color | `Commons.Color.background` | Card surface background |
| accent | color | `Commons.Color.accent` | Active/highlight color (medium severity) |
| urgent | color | `Commons.Color.urgent` | Critical severity (>85%) |
| muted | color | `Commons.Color.muted` | Low severity (<60%) |
| barBackground | color | `Commons.Color.bar.background` | Bar widget background |
| barText | color | `Commons.Color.bar.text` | Bar widget text |
| barActive | color | `Commons.Color.bar.active` | Bar widget active state |
| cornerRadius | int | `Commons.Style.cornerRadius` | Corner radius in px (from Hyprland rounding) |
| fontFamily | string | `Commons.Style.font.family` | "monospace" (FR-004: monospace numbers) |
| fontSizeBody | int | `Commons.Style.font.body` | Body text size (12 px default) |
| fontSizeCaption | int | `Commons.Style.font.caption` | Caption text size (10 px default) |
| spacingSm | int | `Commons.Style.spacing.sm` | Small spacing (4 px default) |
| spacingMd | int | `Commons.Style.spacing.md` | Medium spacing (6 px default) |
| spacingLg | int | `Commons.Style.spacing.lg` | Large spacing (8 px default) |

## Update Behavior

- All properties are QML bindings to `Commons.Color.*` and `Commons.Style.*`. When the host switches themes or changes Hyprland rounding, the singletons update and the bindings propagate immediately — no polling, well within the 2 s requirement (Constitution Principles I and II).
- `Commons.Style.cornerRadius` is re-queried from `hyprctl getoption decoration:rounding` on Hyprland `configreloaded` events (with a 200 ms debounce). Verified: `hyprctl` exists on this machine and returns JSON `{"option": "decoration:rounding", "int": 0, "set": true}`.

## Fallback Palette (Constitution Principle I exception)

If theme data is unreadable (both `Commons.Color` and `Commons.Style` fail to initialize), `ThemeAdapter` exposes one clearly marked `FALLBACK` palette and logs a warning exactly once:

| Token | Fallback Value |
|-------|----------------|
| FALLBACK.foreground | #cacccc |
| FALLBACK.background | #101315 |
| FALLBACK.accent | #7aa2f7 |
| FALLBACK.urgent | #f7768e |
| FALLBACK.muted | #707880 |
| FALLBACK.cornerRadius | 8 |

The fallback values match the current Omarchy default theme observed in research.md. The warning is logged via `console.warn("hwcard: theme data unreadable, using FALLBACK palette")` — once only, never repeated (Principle VI).

## What the Adapter Does NOT Do

- Does not read `~/.local/state/omathy/current/theme/colors.toml` directly
- Does not run `hyprctl` directly (that is `Commons.Style`'s responsibility)
- Does not cache theme values across restarts (theme is always live from the host)
- Does not expose hardcoded colors except the documented FALLBACK palette

## UI Binding Rule

Every UI component binds to `ThemeAdapter.<token>` for colors, radius, fonts, and spacing. No component may contain a literal color string (e.g. `"#ff0000"`) or a literal radius number except inside `ThemeAdapter.qml`'s FALLBACK block. Violating this is a Constitution Principle I violation.
