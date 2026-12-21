# CS# Suite: Design Language

Read this before changing any UI in ClipSharp or CoachSharp. It covers both apps and extends
`ClipSharp Live\design-system\MASTER.md` (tokens only, ClipSharp only).
Written 2026-12-21 from the code and from both UIs running in a browser.

## 1. The idea

**A tactical instrument, not a dashboard.** Dark, flat, dense and quiet. The interface is grey;
colour appears only when it means something. The player should find the number they need at a glance,
often on a second monitor between rounds.

- **Quiet chrome, loud data.** Labels are muted, values are bright and monospaced.
- **Lines, not boxes.** Structure comes from 1px hairlines and spacing. One card level at most.
- **Amber means "you can act here".** It marks the main action, the current tab, the selected row.
- **Dense but steady.** Rows never change height on hover; numbers never shift sideways.
- **Everything is offline.** Fonts and art are bundled. No CDN, no framework, no build step.

The apps are siblings: same tokens, top bar, buttons and tables. ClipSharp is a **tool** (tables,
progress, forms). CoachSharp is a **reader** (KPIs, pillars, trends, map art). Map photography belongs
to CoachSharp only, faded behind text at 20 to 40% opacity.

## 2. Tokens

Defined in `:root` of each app's `wwwroot/styles.css`. Always use the variable, never the hex.

| Token | Value | Use |
| --- | --- | --- |
| `--bg-canvas` | `#0B0E14` | Window, inset wells, video and radar backdrops |
| `--bg-surface` | `#111620` | Top bar, panels, inputs, modals |
| `--bg-elevated` | `#171D2A` | Buttons, chips, popovers, toasts |
| `--bg-hover` | `#1E2634` | Hover |
| `--border-hairline` | white 6% | All structure and dividers |
| `--border-hi` | white 14% | Hovered controls, modals, table header rule |
| `--text` | `#E8ECF3` | Values and copy |
| `--muted` | `#8792A4` | Labels, metadata, units |
| `--accent` / `-hover` / `-hi` | `#F59E0B` / `#D97706` / `#FBBF24` | Action / pressed / amber text on a tint |
| `--ok` | `#10B981` | Good, ready, won, archived |
| `--warn` | `#F59E0B` | Caution (same amber as accent; always pair it with words) |
| `--err` / `--err-muted` | `#EF4444` / `#D96B6B` | Bad, lost, failed / destructive button text |
| `--blue` | `#38BDF8` | Special kills, CT side, ideal path, second series |
| `--radius` | `3px` | Default corner |

- **Tint recipe** for every status chip: `--x` text, `--x-bg` fill (about 11%), `--x-bd` border (about 32%).
- **CoachSharp aliases:** `--text-dim` = `--muted`, `--font-mono` = `--mono`. Do not add more aliases.
- **`color-scheme: dark` must stay in `:root`.** Without it, native checkboxes, date pickers and
  dropdown lists turn white.
- **Contrast:** `--text` is at least 12.8:1 and `--muted` at least 4.8:1 on all four backgrounds.
  `--err` drops to 4.0:1 on `--bg-hover`, so avoid small red text on hovered rows.
  `#475569` is about 2.4:1: decorative strokes only, never text.

## 3. Type

| Voice | Font | Use |
| --- | --- | --- |
| Display | Barlow Condensed 600/700 | App name, tabs, table headers, section titles, `ACE`/`4K` tags |
| UI | Barlow 400 to 700 | Everything you read or press |
| Data | JetBrains Mono 400 to 600 | Numbers, IDs, paths, times, protocol badges |

- Base is 13px / 1.4. Working sizes: 11, 12, 13, 14, 16. Hero numbers 15 to 18.
  9.5 to 10.5px is for badges and axis labels only.
- **UPPERCASE** (tracked 0.04 to 0.06em): app name, tabs, table headers, modal titles, kill tags.
  **Sentence case**: section titles, KPI labels, form labels, buttons.
- `tabular-nums` on anything numeric that can update or sit in a column.
- Form controls do not inherit fonts by default. The base rule
  `button, input, select, textarea { font-family: inherit; }` prevents an Arial fallback.

## 4. Space and shape

- Spacing steps: 4, 6, 8, 12, 16. Panel padding is 12 x 14. Gap between panels is 12.
- Heights: top bar 38, button 28, small button 24, input 26, window button 40 x 38.
- Corners: 2px chips, 3px controls, 4px CoachSharp panels. Circles only for dots and spray nodes.
- Shadows only on things that float: popover, modal, drawer, toast, render bar.

## 5. Components

- **Buttons.**
  - *Primary* (amber fill, dark bold text): the one main action of the view. Aim for one, two at most.
    A section-level save or an app promo is secondary.
  - *Secondary* (`.btn`): everything else.
  - *Destructive* (`.btn-danger`): muted red text, red tint on hover only. Never filled red.
  - *Ghost* (`.btn-ghost`): inline helpers such as Expand and Dismiss.
- **Selected / on:** amber tint plus amber border for a chosen filter or subtab; 2px amber underline for
  tabs; 2 to 3px amber left bar for rows. In CoachSharp's Live tab, amber-filled `ON` buttons are toggles.
- **Tables:** transparent, hairline rows, sticky uppercase header, numbers right-aligned.
  In-cell bars show magnitude behind the number.
- **Severity stripe:** a 2 to 3px left or top edge in ok / amber / err carries the verdict on match cards,
  pillars, round rows and the overlay. Colour is never the only signal: add WIN, LOST or a value.
- **Action note:** amber left bar, bold "Action:", then one concrete instruction.
- **Settings row:** muted label left, control right, hairline below. Labels need `for`.
- **Progressive disclosure:** Demos rows show a summary at rest and full controls on hover, focus or select.
- **Modal** for a decision, **drawer** (CoachSharp) for depth, **toast** for a result.
- **Icons:** inline SVG or CSS masks in `currentColor`, from `js/icons.js`. No icon font, no emoji.

## 6. Motion

80 to 150ms, ease, on colour, border and opacity. No bounces, no entrances beyond a 90ms view fade.
`prefers-reduced-motion` switches it off.

## 7. Words

Short, direct, player vocabulary: "Greedy re-peeks", "Cut dead gaps (>18s)".

- Buttons are verbs: Scan, Sync, Render, Restore.
- Coaching says what to do next, not only what went wrong.
- Before anything with a cost (closing CS2, deleting, vaulting), say exactly what will happen.
- When something is hidden, capped or skipped, say so and give the number.

## 8. Window sizes

Check the smallest window first: **ClipSharp 980 x 620, CoachSharp 760 x 540**.

| App | Breakpoints |
| --- | --- |
| ClipSharp | 1440 (3-column settings), 1240 (compact Demos table), 1140, 1060, 860, 760; height 640 |
| CoachSharp | 1240 (radar beside inspector), 1180, 1080, 920, 800, 600; height 660 |

The Demos table uses fixed columns. If you add or widen one, recheck that Weapons keeps at least 200px at 980.

## 9. Overlay and other surfaces

- **In-game overlay** (`OverlayWindow.cs`, GDI) cannot use the CSS. It repeats the palette as `Rgb(...)`:
  canvas background, `#232B38` border, severity stripe, and Segoe UI at 10 to 13px scaled by DPI.
  Change a token and you must change it there too. It must stay click-through and outside the CS2 HUD zones.
- **Avalonia ports** repeat the palette in `Theme.axaml` and `MainWindow.cs` (CoachSharp also in `RadarMapControl.cs`).
  They were not run for this document.
- **Native window colours** live in `MainWindow.cs`: caption `#161920`, border `#2A303D`.

## 10. Before you ship a UI change

1. `node --check` on each edited JS file.
2. `dotnet test`: `UiTokenTests` fails if a CSS variable is used but never defined.
3. View it at minimum size and at 1280 x 820, with data and empty.
4. Hover and select a row: nothing may jump.
5. Tab through it: the amber focus ring must be visible.

## 11. Known debt

- The shared part of `styles.css` is copied into both apps and has drifted slightly. No sync check covers it.
- `coach-layout.css` still has about 80 raw hex values that equal a token.
- About 150 CSS classes per app are not referenced by name in the HTML or JS. ClipSharp still carries the old
  Coach styles. Check for names built at runtime before deleting any.
- Sortable table headers respond to the mouse only.
- CoachSharp's Peek Duel start hint overlaps the "Mid Cover Pillar" label drawn on the canvas.
