# CS# Suite — Synergy, Vault, Overlay & Polish Design

Date: 2026-12-20
Scope: `ClipSharp` (`ClipSharp Live` / `ClipSharp Prototype`) & `CoachSharp` (`CoachSharp Live` / `CoachSharp Prototype`)
Status: Final draft — pending user approval of finalized design

## Intent & Why
ClipSharp and CoachSharp were split into two standalone Native AOT Win64 apps sharing one SQLite database and demo archive, yet today they behave mostly like strangers:
- `ClipSharp.Core` and `CoachSharp.Core` have already drifted (8 duplicated files totaling `5,678` / `5,688` lines; `ClipSharp.Core` lacks `MapHeatPoint.HeldWeapon` / `hw`).
- Cross-app navigation drops target context (`ClipSharp` ignores CLI match/demo arguments; neither app writes its active `exe_path`; ClipSharp has no CoachSharp handoff or awareness).
- `CoachSharp` lacks tray/low-RAM mode, global overlay hotkey, CS2-monitor/DPI-aware overlay positioning, freezetime contextual tips, multi-level radar splits (`de_nuke`, `de_vertigo`), spray cadence audio, counter-strafe drill, and unit tests.
- `ClipSharp` discards non-highlight demos permanently (preventing death review & telemetry backfill), lacks per-clip start/end tick nudging, cannot render fast 6s death clips, and lacks archive hardlink health/repair tooling (recently causing `221.25 GiB` of broken hardlinks on a folder move).

## Goals
1. Eliminate shared-Core drift between the two standalone GitHub repos without adding git submodules.
2. Make jumping between CoachSharp and ClipSharp instant and bidirectional — preserving target match, round, and tick — plus live DB refresh when ClipSharp finishes scanning.
3. Add a lossless, opt-in **Demo Vault** (`.dem.gz`, SHA-256 verified) for user-approved archiving/restoring of non-highlight or older demos.
4. Add fast, no-blur **6s Death Review Clips** (`-4s` to `+1s`) and **per-clip start/end tick nudge** using ClipSharp's existing persistent CS2 session pipeline.
5. Upgrade CoachSharp with tray mode + low-RAM idle, global overlay hotkey (`Ctrl+Alt+O`), CS2-monitor/DPI-aware overlay with contextual freezetime tips, Nuke/Vertigo `Z`-layer radar filtering, synthesized RPM shot-cadence audio, a separate **Counter-Strafe** trainer mode, and unit tests.
6. Add an **Archive Hardlink Health & Safe Repair** panel in ClipSharp (logical vs unique on-disk GiB, SHA-256-verified re-hardlink respecting mutable-file exclusions, and hardlink-safe archive move).

## Non-Goals
- No git submodules, monorepo collapse, or breaking `ClipSharp`'s fork ancestry with `paigedjj/cs2-clipper`.
- No lossy/synthetic `.dem` reconstruction (Source 2 replays cannot be rebuilt byte-exact from telemetry alone).
- No process injection, memory reading, or game-file patching in CoachSharp's overlay (VAC-safe GSI + topmost click-through GDI window only).
- No auto-commit / auto-push.
- No pre-launch repo-hygiene items (CoachSharp CI workflow, issue templates, real screenshots, version bumps) — deferred until after this work per user request.

## Anti-Goals
- Never break legacy `%LOCALAPPDATA%\CS2Clipper\matches.db`, `settings.json`, or mutex `Local\CS2ClipperNet_SingleInstance`.
- Never break older SQLite rows missing new optional JSON fields (`z`, `tk`, `hw`).
- Never hardlink runtime-written mutable CS2 files or live Steam directory files (`CasPoolManager` safety invariant).
- Never cover the CS2 buy menu or steal window focus with the overlay.
- Never kill an active `cs2.exe` match without user confirmation.

## Constraints
- Windows x64, .NET 10, Native AOT (`PublishAot=true`), WebView2 embedded UI (`app.clipsharp.local` / `app.coachsharp.local`).
- Zero new heavy native dependencies; prefer .NET 10 BCL (`GZipStream`, `SHA256`, `NamedWaitHandle`/named events, Win32 P/Invokes already patterns in the repo).
- `AGENTS.md` workflow: sync `ClipSharp Prototype\` and `CoachSharp Prototype\` up to `Live\` first; develop and verify in `Prototype\`; promote verified changes to `Live\`.
- Shift Left: add targeted unit tests alongside every Core change; run `node --check`, tests, AOT publish checks, and `--selftest` before promoting to `Live\`.
- No double quotes `"` in PowerShell commands issued by agent tooling; never leave loose `*.pdb`/`*.dll` in `dist\`.

---

## Approaches Considered

### Shared Core Synchronization (User selected **Option A**)
- **Option A — Sync script + drift contract test (Selected):** Keep `ClipSharp` and `CoachSharp` fully standalone GitHub repos. Maintain a canonical mirror list + PowerShell/Python sync script in `C:\dev\CSharpSuite\scripts\sync-core.ps1` (rewriting only namespace headers `ClipSharp.Core` ↔ `CoachSharp.Core`), plus a drift test comparing normalized content hashes. Zero clone friction for GitHub users and clean fork history for `ClipSharp`.
- **Option B — Third `cs2-core` repo as git submodule (Rejected):** True single source of truth, but breaks simple standalone clones/downloads and complicates PRs to `paigedjj/cs2-clipper`.
- **Option C — Monorepo (Rejected):** Destroys independent repo topology and `ClipSharp`'s upstream fork link.

### Vault Compression Format
- **Measured on real user demo** (`match730_003860038789980225834_0565021056_455.dem`, `116.8 MB`, 10 MB mid-match sample):
  - `gzip -6`: **`72.5%`** (`~28%` saved, `0.23s`/10 MB ≈ `~3–6s` per full demo).
  - `lzma -3`: **`62.0%`** (`~38%` saved, `2.36s`/10 MB ≈ `~30–60s` per full demo — 10× slower).
- **Selected:** Standard **`.dem.gz`** (`System.IO.Compression.GZipStream`, `CompressionLevel.Optimal`, built into .NET 10 BCL, zero new packages, Native AOT safe, natively drag-and-drop readable by ClipSharp and 7-Zip). Note clearly in UI that CS2 demos are already Snappy-compressed internally, so lossless compression saves ~25–30% while keeping 100% playable fidelity.

### 6s Death Review Clip Cost
- FFmpeg encoding of 6s `1080p60` (or `720p60`) with **no `blur`/VapourSynth/SVP**: `~2–4s` encode, `~4–8 MB` MP4.
- Real cost is CS2 map load: **`~20–35s` cold** (`~2.5–3.5 GB` RAM); **`~8–12s` warm** when `keep_cs2_open = true` rolls back the same demo.
- **Selected:** Queue a dedicated **Review preset** (no blur, `60fps`, fast seek, auto-switches to Exports tab on completion) and display estimated time (`~25s cold · ~10s warm`) on the trigger button.

---

## Phased Architecture & Design Decisions

### Phase 0: Prototype Sync
- Mirror the committed `ClipSharp Live\` and `CoachSharp Live\` working trees into `ClipSharp Prototype\` and `CoachSharp Prototype\` as **plain sandboxes** (no `.git`, `bin`, `obj`, or `dist` folders copied).
- *(Builder-check safety note)* Before overwriting `ClipSharp Prototype\`, copy `tests\CS2Clipper.Core.Tests\CoachingTests.cs` and `GsiRoundCoachTests.cs` into scratch as reference material for Phase 1's `CoachSharp.Core.Tests` (all CoachSharp runtime features already live in `CoachSharp Live\`).
- Add a small `SANDBOX.md` marker inside each Prototype folder stating it is a local dev sandbox (never commit directly; promote verified diffs to `Live\`).

### Phase 1: Foundation, Drift Elimination & Schema
1. **Shared Core sync (`C:\dev\CSharpSuite\scripts\sync-core.ps1`):**
   - Canonical list of the 8 shared files: `CoachingModels.cs`, `CoachingTelemetry.cs`, `CoachingEngine.cs`, `DemoAnalyzer.cs`, `DemoModels.cs`, `MatchLedgerStore.cs`, `Cs2GsiListener.cs`, `SteamEnvironment.cs` (plus any helper they directly depend on discovered during sync).
   - Canonical master for coaching/telemetry files: `CoachSharp` (`hw` already present); canonical master for demo/ledger/GSI/env updates clearly documented; script accepts `-Direction CoachToClip | ClipToCoach | Check`.
   - `-Direction Check` normalizes `ClipSharp.Core` / `CoachSharp.Core` namespaces + line endings and fails non-zero on any byte diff.
2. **SQLite concurrency (`MatchLedgerStore.cs`):**
   - Add `PRAGMA busy_timeout=5000;` alongside `PRAGMA journal_mode=WAL;` inside `Open()` (per-connection!) so concurrent writes/reads between ClipSharp scanning and CoachSharp reading never throw `SQLITE_BUSY`.
3. **`MapHeatPoint` optional fields (`CoachingModels.cs` + `CoachingTelemetry.cs`):**
   - Add optional nullable fields defaulting cleanly on deserialization:
     - `[property: JsonPropertyName("z")] int? Z = null` — player world Z height (for Nuke/Vertigo upper vs lower radar layer).
     - `[property: JsonPropertyName("tk")] int? Tick = null` — exact demo tick of kill/death/nade event (for 6s death clip seeking).
   - Capture `z` and `tk` in `AddHeatPoint` call sites (`k`, `d`, `f`, `s`), and re-check `MaxHeatPointsPerPlayer` (bump `80` → `180` so long overtime matches don't truncate utility/death dots; keep JSON compact via null-omission / default values).
   - Add `HeldWeapon` (`hw`) into `ClipSharp.Core` via `sync-core.ps1`.
4. **Shift-Left Unit Tests for CoachSharp (`tests/CoachSharp.Core.Tests`):**
   - Add xUnit test project referencing `CoachSharp.Core` covering:
     - Legacy `MapHeatPoint` JSON deserialization without `z`, `tk`, `hw`.
     - `CoachingEngine` aggregation invariants (TTD >= `150ms`, v2-only filtering, empty match list).
     - `Cs2GsiListener` phase transitions (`freezetime` ↔ `live` ↔ `over` ↔ `gameover`) and freezetime tip threshold (`>=3` deaths).
     - `DemoVault` compress → SHA-256 verify → restore round-trip and corrupt-archive rejection.
     - `CoreSync` drift check.

### Phase 2: Bidirectional Synergy & Deep-Linking
1. **Shared Suite Registry (Our call — keeps standalone CoachSharp isolated):**
   - `ClipSharp` writes `suite.json` and consumes `clipsharp_action.json` under `SteamEnvironment.GetAppDataDir()` (`%LOCALAPPDATA%\CS2Clipper\` on legacy installs, `%LOCALAPPDATA%\ClipSharp\` on new installs).
   - `CoachSharp` writes its pointer (`suite_coach.json`) and consumes `coachsharp_action.json` under `CoachPaths.GetCoachDataDir()` (`%LOCALAPPDATA%\CoachSharp\` or legacy `%LOCALAPPDATA%\CS2Coach\`), and reads ClipSharp's `suite.json` **read-only** so a standalone CoachSharp install never pollutes ClipSharp's directory or falsely disables `LocalDemoWatcherService`.
   - Update `ClipperPresenceDetector.cs` to check `suite.json` first and check **both** legacy `%LOCALAPPDATA%\CS2Clipper\` and `%LOCALAPPDATA%\ClipSharp\` (fixing the legacy gap). Add mirror `CoachPresenceDetector` in `ClipSharp.App` checking `suite_coach.json`, mutex/PID, and AppData paths.
2. **Named Cross-App Signals:**
   - `Local\CSharpSuite_LedgerUpdated` (`EventWaitHandle`, AutoReset): ClipSharp signals after scan/sync writes to `matches.db`; CoachSharp listens on a background thread and auto-refreshes overview + triggers a **Post-Match Summary Card** toast/drawer (3 highlights/positives, 2 focus fixes, 1-click "Render highlight in ClipSharp") when a new match ID arrives while idle/post-match.
   - `Local\ClipSharp_ActionReady` & `Local\CoachSharp_ActionReady`: Wake already-running target app to read and atomically consume its pending action JSON (stale >30s ignored).
3. **Supported Deep-Link Actions (Our calls on contract & contention):**
   - **CoachSharp → ClipSharp:**
     - `open_match` (`match_id`, `demo_path`): Focuses ClipSharp, switches to Demos, filters to that match.
     - `render_death_clip` (`match_id`, `steamid64`, `demo_path`, `round`, `tick`): Focuses ClipSharp, verifies demo + victim `steamid64` server-side (re-parsing the demo if absent from `ScanService.GetParsedMatches()`, auto-restoring from Vault with progress notice if vaulted), creates a transient **`review`** `HighlightItem` (`StartTick = max(0, tick - 4*tickrate)`, `EndTick = min(maxTick, tick + 1*tickrate)`, `label = "Death R{round}"`, no blur), queues it, and switches to Exports on completion.
     - **Contention:** Never kills foreign `cs2.exe`; surfaces a clear `CS2_RUNNING` or "Batch already running — try again when current render finishes" notice instead of overwriting an active batch.
   - **ClipSharp → CoachSharp:**
     - If CoachSharp is discovered via `suite_coach.json`/mutex/path, promo banner switches from `"Get CoachSharp"` → `"Open CoachSharp"` (launches or focuses CoachSharp).
     - Each match group/row gets a compact `"Coach"` action launching `open_match` inside CoachSharp's Match Review Drawer.
4. **ClipSharp CLI Support (`Program.cs`):**
   - Accept `--open-match <id>`, `--demo <path>`, `--render-death --match <id> --steamid <sid64> --round <n> --tick <t>` (plus bare `<path>.dem` for backward compatibility). Write `clipsharp_action.json` + signal `Local\ClipSharp_ActionReady` when single-instance mutex already exists; otherwise consume locally after WebView2 initializes.

### Phase 3: CoachSharp Polish
1. **Tray Mode, Low-RAM Idle & Overlay Hotkey (`CoachCompanionWindow.cs`):**
   - Match ClipSharp's chrome behavior (user delegated #4): **`X` = exit cleanly**, add a **4th titlebar button = hide to tray** (keeps GSI listener, overlay, and ledger watcher alive; trims working set via `K32EmptyWorkingSet` + WebView2 `MemoryUsageTargetLevel.Low`).
   - Win32 tray menu (`Shell_NotifyIconW`): *Open CoachSharp*, *Overlay: On/Off*, *Pause Auto-Import* (status line), *Quit*.
   - Global hotkey via `RegisterHotKey`: default **`Ctrl+Alt+O`** (persisted in `CoachSettings.json`, UI toggle/info in Live tab) to toggle overlay visibility/peek mid-game. Handle registration failure gracefully with non-fatal status text (never crash if another app owns the combo).
2. **CS2-Monitor/DPI-Aware Overlay + Freezetime Tip (`OverlayWindow.cs`, `Cs2GsiListener.cs`):**
   - Resolve `cs2.exe` main window handle (cached, refreshed before showing) → `MonitorFromWindow` + `GetMonitorInfoW` (`rcWork` / `rcMonitor`) + `GetDpiForMonitor` (fallback to primary monitor + 96 DPI). Scale width (`340px` base × DPI factor), padding, and font height proportionally.
   - Keep `WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_TRANSPARENT | WS_EX_NOACTIVATE | WS_EX_LAYERED` (never steals focus, click-through, `right-top` default stays clear of buy menu).
   - **Freezetime Tip** (toggle in Live tab, default **On**): when `round.phase` transitions into `"freezetime"`, query `matches.db` (cached per `map` + `team` pair for the current match) for the worst losing sightline/discipline leak with `>= 3` deaths/incidents and show a compact 1-line muted amber banner (e.g., `"Mirage CT · Mid >30m (8K/20D): smoke first or hold Window"`). Auto-hide immediately when `round.phase == "live"`.
3. **Multi-Level Radar Split (`de_nuke`, `de_vertigo`) — User selected Option A:**
   - Fetch and bundle `de_nuke_lower.webp` and `de_vertigo_lower.webp` (`1024×1024`) into `CoachSharp.App\wwwroot\radars\`, add attribution in `THIRD_PARTY_NOTICES.md`, and verify coordinate projection (same `pos_x`/`pos_y`/`scale` vs lower-specific offset).
   - Detect multi-level maps (`de_nuke`, `de_vertigo`) in Maps tab and render an **`All | Upper | Lower`** segmented pill next to the side filters; selecting `Upper` or `Lower` swaps the radar image (for `Lower`) and filters plotted points by `z`.
   - Thresholds verified against CS2 official radar `verticalsections` constants (e.g., `de_nuke` around `z ≈ -495`, `de_vertigo` around `z ≈ 11700`). Points with `z == null` (legacy rows) remain visible under `All` and are excluded from `Upper`/`Lower` with a subtle tooltip note (*"Legacy row — rescan demo for elevation"*).
4. **2D Spray Trainer Cadence Audio & Separate Counter-Strafe Mode (`spray.js`):**
   - **Shot-cadence audio:** Synthesized Web Audio API short click/thump fired on each real RPM tick during a spray burst (zero bundled audio assets, works offline). Mute toggle persisted in `localStorage`, default **On**.
   - **Counter-Strafe mini-mode** (user picked #5: **separate selection**): Add a 3rd tab pill inside `.spray-mode-switch` (`Match Analysis` | `2D Practice` | `Counter-Strafe`).
     - User holds `A`/`D` (simulated velocity bar with CS2 ground friction curve), releases/counter-taps opposite key, and clicks M1.
     - Measures release→opposite-tap ms, residual velocity at shot (`u/s` — green if `<= 34%` max weapon speed where CS2 rifle accuracy applies), rolling average + last 10 shots sparkline, and best streak.

### Phase 4: ClipSharp Polish
1. **Opt-In Lossless Demo Vault (`DemoVaultService.cs` + `archive.js` / `demos.js` / `settings.js`) — Our calls on storage & UI:**
   - **Schema (preserves existing `matches.status` `'kept' | 'discarded'` queries):** Add idempotent nullable columns to `matches` via `ALTER TABLE`: `vault_path TEXT`, `vault_sha256 TEXT`, `vault_orig_name TEXT`.
   - **Vault location:** `<ArchiveRoot>\vault\<proto>\<match_id>.dem.gz`. If `AppSettings.ArchiveRoot` is empty, fall back to `CasPoolManager.DefaultArchiveRoot(csgoDir)` (or prompt folder picker if no CS2 drive is found).
   - **UI visibility:** Dedicated **Vault** section inside the **Archive** tab (with a count chip and quick jump from Demos) so `ScanService`'s fast `.dem` scan stays untouched; single-click **Vault** button on match rows plus bulk **Vault Non-Highlights** approval modal showing exact count, current GB, and estimated `.dem.gz` GB (`~72%`).
   - **Atomic verified compress:** Streams `.dem` → `.tmp.dem.gz` via `GZipStream(CompressionLevel.Optimal)` → computes source SHA-256 while reading → decompress-verifies `.tmp.dem.gz` SHA-256 + byte length → atomically renames to `.dem.gz` → records `vault_path`/`vault_sha256`/`vault_orig_name` → **only then** deletes the original `.dem`.
   - **Restore (manual or auto-on-render/death-clip):** Decompresses `.dem.gz` → `vault_orig_name` in active demo path (verifying SHA-256) in `~1–3s`; supports optional *"Re-vault after render"* checkbox.
   - **No breaking change to Value Gate:** Value Gate continues to keep `3K+`/`1v2+` demos; Settings adds an explicit opt-in **"Vault instead of delete"** toggle (default **Off**).
2. **Per-Clip Start/End Tick Nudge (Our call on multi-cluster & persistence):**
   - Expandable inline controls on ClipSharp highlight rows (`Pre -2s / +2s`, `Post -2s / +2s` + duration preview).
   - Persisted server-side in a lightweight `highlight_nudges` map inside ClipSharp state (`pre_delta_s`, `post_delta_s`, clamped `[-10s, +15s]`) so nudges survive rescans and restarts.
   - Applied server-side in `RenderService`: adjusts `Segments[0].StartTick` and `Segments[^1].EndTick` (preserving dead-time cuts when `AutoCutDeadTime` is on) and `StartTick`/`EndTick` for single-segment clips, clamped strictly to `[0, maxTick]` with `StartTick < EndTick`.
3. **6s No-Blur Death Review Clips (Our call on session preservation):**
   - Add dedicated `"review"` variant in `VariantDefinitions.cs` that **skips blur** (`blur = false`) and **keeps current `RenderRes`/`Stretch`** so warm `keep_cs2_open` sessions stay `~8–12s` without recycling CS2.
   - Displays wall-time estimate (`~25s cold · ~10s warm`).
4. **Archive Hardlink Health & Safe Repair (`ArchiveHealthService.cs` + `archive.js`) — Our calls on scope:**
   - Scans `<ArchiveRoot>\anchors\*` **and** `<ArchiveRoot>\pool\*` (counting `overlays\` read-only too for accurate GiB totals) on demand on a background thread with progress & cancel; reports **Logical GiB**, **Unique On-Disk GiB**, **Hardlink Savings GiB**, and **Reclaimable Duplicate GiB** (inode-grouped, SHA-256 verified).
   - **Re-hardlink Repair:** Strictly enforces `CasPoolManager`'s non-mutable file exclusions (never touches live Steam folder, never hardlinks runtime-written configs/logs). Atomic temp hardlink + `File.Move` replace only on identical SHA-256.
   - **Hardlink-Safe Move:** In-app action for **same-volume `Directory.Move`** (atomic rename + `settings.json` update, refusing while CS2/scans/Vault jobs are active); shows a clear copy/move command hint for cross-volume moves.

---

## Error Handling & Edge Cases (Shift Left)
- Missing `suite.json`, stale PID, or moved executable: silently fall back to existing discovery + GitHub URL; never crash either app.
- Corrupt `.dem.gz` in Vault: verification catches hash mismatch before deleting raw `.dem` (on Vault) or fails loudly with intact `.dem.gz` (on Restore).
- Missing `tick` (`tk == null`) on legacy death dots: CoachSharp disables **"Watch Death (6s)"** with tooltip *"Rescan demo to enable tick-accurate death clips"* instead of guessing a tick.
- `SQLITE_BUSY` across apps: `PRAGMA busy_timeout=5000;` prevents transient failures during scans.
- `RegisterHotKey` conflict: logs warning, surfaces inline note in Live tab, app runs normally without hotkey.
- Multi-monitor disconnect or minimized `cs2.exe`: overlay falls back to primary monitor work area and clamps coordinates inside visible bounds.

## Left to the Builder
- Exact Win32 icon/tray bitmap reuse (`favicon.ico` / `icon.png`).
- Exact `de_nuke` / `de_vertigo` `split_height` constants verified against CS2 map metadata / `MurkyYT/cs2-map-icons` radar specs.
- Exact UI styling of Vault modal, tick-nudge popover, Post-Match Summary Card, and Archive Health card (must follow existing unified dark CS# Suite design language & responsive breakpoints).
- Exact `Counter-Strafe` keybind display and CS2 velocity curve numbers (using CS2 rifle max speed `215–250 u/s` and `34%` accuracy threshold).
- Schema column additions in `matches.db` (`vault_path` / `vault_sha256` if added) must use `ALTER TABLE ... ADD COLUMN` guarded idempotently for existing databases.
