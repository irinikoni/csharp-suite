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

## ClipSharp Live (`ClipSharp.exe` — `25.26 MB`)
- Solution & projects renamed: `ClipSharp.sln`, `ClipSharp.Core`, `ClipSharp.App`, `ClipSharp.Core.Tests`, `ClipSharp.App.Tests` (`134` text files updated; `paigedjj/cs2-clipper` upstream URLs preserved).
- Window/host/UI: `ClipSharpMainWindow`, `app.clipsharp.local`, `"ClipSharp"`.
- Coach tab cleanly removed; v2 telemetry synced into `ClipSharp.Core`.
- Vault (`DemoVaultService`), highlight nudges (`highlight_nudges` + `DemoAnalyzer.ApplyHighlightNudge`), `"review"` export variant (no blur, native res, skips match finalization on transient review), Archive Health (`ArchiveHealthService`, reuses `CasPoolManager`), and `SuiteBridge`/`CoachPresenceDetector`.
- Verified 2026-12-21: **`360 / 360` tests passed** (`313` Core + `47` App), **`SELFTEST_OK map=de_dust2 players=11 rounds=16 proto=14137 qrlen=7982`**.
- SHA-256: `3ee3384ac34d1c804ccbd9878dea971e6d81b65234cecf88f479498c4e9efbe6` (`26,483,200` bytes; `dist\ClipSharp\` ships only `ClipSharp.exe` + `SHA256SUMS.txt`).

## CoachSharp Live (`CoachSharp.exe` — `20.67 MB`)
- Solution & projects renamed: `CoachSharp.slnx`, `CoachSharp.Core`, `CoachSharp.App`, `CoachSharp.Core.Tests` (`31` text files updated).
- Window/host/UI: `CoachSharpMainWindow`, `app.coachsharp.local`, `"CoachSharp — Companion"`.
- Frameless dark Win32 chrome (`WM_NCCALCSIZE` always returns `0`, `WM_NCACTIVATE` returns `1`, `SWP_FRAMECHANGED` before `ShowWindow`, `SaveBounds` ignores zoomed/iconic states).
- Tray hide + `K32EmptyWorkingSet`, global `RegisterHotKey` parsed via `CoachSharp.Core\Win32\HotkeyParser.cs`, and `SuiteBridge`/`ClipperPresenceDetector`.
- **5 tabs + Single-Match Review Drawer**:
  - **Home**: Flat KPI + 6-pillar strip, horizontal 4-col **Form & Trends** strip (3×2 when expanded), 4 elevated Quick-Jump Hub tiles with chevron indicators & spaced tabular metadata, 5 faded-map-art **Recent Match** cards (expandable to full-metrics table) equal-height with top **Focus Drills**.
  - **Mechanics** (unified single tab): **Spray** (Match Analysis + **2D Spray Practice Trainer** + Web Audio RPM tick/mute toggle + **Counter-Strafe** pill) above **Weapon Breakdown** (left) + **Hit Regions & Rank Benchmarks** (right).
    - 12 spray patterns: 3 measured CS2 1.41.9.0 (`AK-47`, `M4A4`, `M4A1-S`) + 9 community-sourced with disclaimer (`Galil AR`, `FAMAS`, `AUG`, `SG 553`, `MP9`, `MAC-10`, `MP7`, `UMP-45`, `P90`).
    - Auto-syncs `sensitivity`, `m_yaw`, `m_pitch`, `cl_crosshair*` from `cs2_user_convars_0_slot0.vcfg`.
    - Raw Pointer Lock (`unadjustedMovement: true`), camera-centered first-person visual recoil (`viewPunch = 0.45 × recoil`), raw-aim Ghost Guide (`gxRaw`/`gyRaw`), preserves starting aim on M1, head + torso hitboxes, distance-scaled targets (`8m`/`16m`/`28m`/`38m`), and losing-sightline drills preferring victim held weapon (`hw`).
  - **Tactics**: **All Tactics** default 2×2 overview with vertical inner stacking so tables never overlap, plus focused single subtabs.
  - **Maps**: Faded official CS2 map art rail (`480×270` WebPs), **`1024×1024` HD depot radars** (all 12 maps + `de_nuke_lower.webp` / `de_vertigo_lower.webp` with `All | Upper | Lower` filter, via `MurkyYT/cs2-map-icons`), dynamic `container-type: size` (`min(100cqw, 100cqh)`) scaling with zero `520px` cap, zoom/pan (`1x–5x`), clickable legend toggles, and **unified side dock** (pinned **Event Inspector** top slot + persistent **Map Analysis** body underneath).
  - **Live**: Real-time GSI listener (port `30078`), VAC-safe click-through monitor/DPI-aware (`MonitorFromWindow` + `GetDpiForMonitor`) end-of-round & freezetime-tip (`FreezetimeTipBuilder`) GDI overlay, **Live Guard** banner (loss streaks, unused util, reload deaths), tray/hotkey controls, and standalone demo watcher.
- Verified 2026-12-21: **`554 / 554` .NET + `8 / 8` JS tests passed**, **`COACH_SELFTEST_OK`**.
- SHA-256: `900a9971f1841abeb2d5dea7c57aaf3e81ac429f712e0b3c6924d5b9df6f4dfb` (`21,675,008` bytes; `dist\CoachSharp\` ships only `CoachSharp.exe` + `SHA256SUMS.txt`).

## Synced Core Files (`scripts\sync-core.ps1`, 9 files identical)
Verified via `sync-core.ps1 -Direction Check -Mode Prototype|Live` (`CoachSharp.Core` ↔ `ClipSharp.Core` namespace-normalized, exact case-sensitive `-cne`):
1. `Demos\CoachingModels.cs`
2. `Demos\CoachingTelemetry.cs`
3. `Demos\CoachingEngine.cs`
4. `Demos\DemoAnalyzer.cs`
5. `Demos\DemoModels.cs`
6. `Data\MatchLedgerStore.cs`
7. `Steam\Cs2GsiListener.cs`
8. `Suite\SuiteProtocol.cs`
9. `Win32\SteamEnvironment.cs`

## Suite Synergy & Engineering Invariants
- **UI & design language**: read `DESIGN.md` (this folder) before any UI change in either app; it covers tokens, components, wording, minimum window sizes and known debt.
- **Suite IPC (`Suite\SuiteProtocol.cs`)**: Named events `Local\CSharpSuite_LedgerUpdated`, `Local\ClipSharp_ActionReady`, `Local\CoachSharp_ActionReady`; validated actions via `SuiteActionValidator` & `CliActionParser` across both cold CLI and warm wake listeners.
- **SQLite Ledger (`MatchLedgerStore.cs`)**: `PRAGMA busy_timeout=5000;`; optional `vault_path`, `vault_sha256`, `vault_orig_name` columns; `RewritePathPrefix` atomically updates `dem_path` and `vault_path` on archive root move.
- **Vault & Archive Health**: `DemoVaultService` compresses/restores demos with temp `.dem.tmp` suffix, `Flush(true)`, and rollback/backup; `ArchiveHealthService` reuses `CasPoolManager` and guards live Steam overlaps.
- **Review & Highlight Nudges**: `"review"` variant in `VariantDefinitions.cs` renders quick no-blur native-res clips without mutating match finalization; `AppSettings.HighlightNudges` (`highlight_nudges`) + `DemoAnalyzer.ApplyHighlightNudge` adjust clip windows; death-review clips default to `-4s` to `+1s` around victim death.
- **Tray, Hotkey & DPI Overlay**: `CoachCompanionWindow` supports tray hide + `K32EmptyWorkingSet`, global `RegisterHotKey` (`HotkeyParser.TryParse`), and `freezetime_tip_enabled` toggle; `OverlayWindow` tracks CS2 monitor/DPI (`MonitorFromWindow`, `GetDpiForMonitor`) and paints `FreezetimeTipBuilder` tips during freezetime.
- **Multi-Level Radar & Mechanics**: `de_nuke_lower.webp` and `de_vertigo_lower.webp` (`1024×1024` RGBA WebP) pair with `z`/`tk` telemetry (`All | Upper | Lower`); `spray.js` provides Web Audio RPM metronome/mute toggle and **Counter-Strafe** practice pill (resets state on `visibilitychange`).
- **TTD**: `TtdMinMs = 150ms`, 16-sample rolling pose buffer (`~500ms`) + `+100ms` `SpottedByMask` radar-cadence compensation.
- **Memory**: both apps dispose WebView2 in the tray (CoachSharp reopens with `?resume=1` and restores tab/filters); create WebView2 only from the message queue, never inside a cross-process `ShowWindow`. Demo parsing ends with an `Aggressive` GC, the only mode that returns heap to Windows.
- **Spray pattern (`SprayTrack` in `CoachingTelemetry.cs`)**: recorded when a burst ends, relative to the enemy being sprayed. `player_hurt` proves target switches, the dead keep their last position, and `DuckAmount` (not `Ducked`) sets eye height.
- **Pre-Aim**: Measured at pre-flick visibility onset instead of `OnWeaponFire`.
- **Telemetry bounds & v2-only aggregation**: `MaxHeatPointsPerPlayer = 180` (`CoachingTelemetry.cs`); optional `z`/`tk` heat fields; TTD & Pre-Aim aggregate only `HasV2Telemetry` rows when any exist.
- **Victim held weapon (`hw`)**: `vp.ActiveWeapon?.ServerClass?.Name` (backward-compatible optional JSON field).
- **Safety**: Never kill `cs2.exe`. Never use double quotes `"` in PowerShell `run_command`. Strip loose `*.pdb` / `*.dll` from `dist\` after Native AOT publish (`12/12` JS files verified with `node --check`).
