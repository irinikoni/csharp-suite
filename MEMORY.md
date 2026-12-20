# CSharp Suite — Project Memory

Last updated: 2026-12-20

## Suite Layout & Workflow
Root workspace: `C:\dev\CSharpSuite`

| Folder | Role |
| --- | --- |
| `ClipSharp Live\` | Stable fork of `paigedjj/cs2-clipper` (`native-aot` branch, remote renamed to `upstream`) |
| `CoachSharp Live\` | Stable standalone Native AOT companion + GSI end-of-round overlay (`main` branch) |
| `ClipSharp Prototype\` | Daily dev/testing sandbox for ClipSharp before promoting verified changes to `ClipSharp Live\` |
| `CoachSharp Prototype\` | Daily dev/testing sandbox for CoachSharp before promoting verified changes to `CoachSharp Live\` |

Promotion flow: build, test, and verify daily changes in `* Prototype\`, then promote verified changes into `* Live\`.

## Recommended GitHub Topology
- **`csharp-suite`** — lightweight hub README linking both apps (`#` is URL-encoded on GitHub, so use `csharp-suite` slug with display title **CS# Suite**).
- **`ClipSharp`** — fork of `https://github.com/paigedjj/cs2-clipper.git` (`upstream` remote preserved on `native-aot`; attach personal fork as `origin`).
- **`CoachSharp`** — standalone repo (`main` branch; release essentials `README.md`, `LICENSE`, `THIRD_PARTY_NOTICES.md`, `SHA256SUMS.txt` already staged).
- **Standing rule**: **Never commit or push by default** unless explicitly asked by the user.

## Shared Runtime Contract & Legacy Compatibility
- Primary paths: `%LOCALAPPDATA%\ClipSharp\` and `%LOCALAPPDATA%\CoachSharp\`.
- Legacy fallback: `SteamEnvironment.GetAppDataDir()` and `CoachPaths.GetCoachDataDir()` automatically keep using existing `%LOCALAPPDATA%\CS2Clipper\` / `%LOCALAPPDATA%\CS2Coach\` data when present so scanned matches are never orphaned.
- Mutexes: `Local\ClipSharp_SingleInstance` and `Local\CoachSharp_SingleInstance` (`ClipperPresenceDetector` checks both `ClipSharp` and legacy `CS2Clipper` mutex/PIDs).

## ClipSharp Live (`ClipSharp.exe` — `24.74 MB`)
- Solution & projects renamed: `ClipSharp.sln`, `ClipSharp.Core`, `ClipSharp.App`, `ClipSharp.Core.Tests`, `ClipSharp.App.Tests` (`134` text files updated; `paigedjj/cs2-clipper` upstream URLs preserved).
- Window/host/UI: `ClipSharpMainWindow`, `app.clipsharp.local`, `"ClipSharp"`.
- Coach tab cleanly removed; v2 telemetry synced into `ClipSharp.Core`.
- Verified: **`232 / 232` tests passed** (`197` Core + `35` App).
- SHA-256: `a0b59899f8b128e7a7110ac93fe608e9debdaeee31805b5b8d9d3bfaf2902852`.

## CoachSharp Live (`CoachSharp.exe` — `19.85 MB`)
- Solution & projects renamed: `CoachSharp.slnx`, `CoachSharp.Core`, `CoachSharp.App` (`31` text files updated).
- Window/host/UI: `CoachSharpMainWindow`, `app.coachsharp.local`, `"CoachSharp — Companion"`.
- Frameless dark Win32 chrome (`WM_NCCALCSIZE` always returns `0`, `WM_NCACTIVATE` returns `1`, `SWP_FRAMECHANGED` before `ShowWindow`, `SaveBounds` ignores zoomed/iconic states).
- **5 tabs + Single-Match Review Drawer**:
  - **Home**: Flat KPI + 6-pillar strip, horizontal 4-col **Form & Trends** strip (3×2 when expanded), 4 elevated Quick-Jump Hub tiles with chevron indicators & spaced tabular metadata, 5 faded-map-art **Recent Match** cards (expandable to full-metrics table) equal-height with top **Focus Drills**.
  - **Mechanics** (unified single tab): **Spray** (Match Analysis + **2D Spray Practice Trainer**) above **Weapon Breakdown** (left) + **Hit Regions & Rank Benchmarks** (right).
    - 12 spray patterns: 3 measured CS2 1.41.9.0 (`AK-47`, `M4A4`, `M4A1-S`) + 9 community-sourced with disclaimer (`Galil AR`, `FAMAS`, `AUG`, `SG 553`, `MP9`, `MAC-10`, `MP7`, `UMP-45`, `P90`).
    - Auto-syncs `sensitivity`, `m_yaw`, `m_pitch`, `cl_crosshair*` from `cs2_user_convars_0_slot0.vcfg`.
    - Raw Pointer Lock (`unadjustedMovement: true`), camera-centered first-person visual recoil (`viewPunch = 0.45 × recoil`), raw-aim Ghost Guide (`gxRaw`/`gyRaw`), preserves starting aim on M1, head + torso hitboxes, distance-scaled targets (`8m`/`16m`/`28m`/`38m`), and losing-sightline drills preferring victim held weapon (`hw`).
  - **Tactics**: **All Tactics** default 2×2 overview with vertical inner stacking so tables never overlap, plus focused single subtabs.
  - **Maps**: Faded official CS2 map art rail (`480×270` WebPs), **`1024×1024` HD depot radars** (all 12 maps via `MurkyYT/cs2-map-icons`), dynamic `container-type: size` (`min(100cqw, 100cqh)`) scaling with zero `520px` cap, zoom/pan (`1x–5x`), clickable legend toggles, and **unified side dock** (pinned **Event Inspector** top slot + persistent **Map Analysis** body underneath).
  - **Live**: Real-time GSI listener (port `30078`), VAC-safe click-through end-of-round GDI overlay, **Live Guard** banner (loss streaks, unused util, reload deaths), and standalone demo watcher.
- Verified: **`COACH_SELFTEST_OK`**.
- SHA-256: `cfe53f96ab433e521056f73763ac053606bf112ac9f6cb257c929b9bca7da4cd`.

## Engineering Guardrails
- **TTD**: `TtdMinMs = 150ms`, 16-sample rolling pose buffer (`~500ms`) + `+100ms` `SpottedByMask` radar-cadence compensation.
- **Pre-Aim**: Measured at pre-flick visibility onset instead of `OnWeaponFire`.
- **v2-only aggregation**: TTD & Pre-Aim aggregate only `HasV2Telemetry` rows when any exist.
- **Victim held weapon (`hw`)**: `vp.ActiveWeapon?.ServerClass?.Name` (backward-compatible optional JSON field).
- **Safety**: Never kill `cs2.exe`. Never use double quotes `"` in PowerShell `run_command`. Strip loose `*.pdb` / `*.dll` from `dist\` after Native AOT publish.
