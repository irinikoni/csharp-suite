# CS# Suite — Synergy, Vault, Overlay & Polish Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Do **not** run `git commit` or `git push` unless the user explicitly asks.

**Goal:** Eliminate shared-Core drift between ClipSharp and CoachSharp, add true bidirectional match/round/death-tick deep-linking with live DB sync, add the lossless opt-in Demo Vault, per-clip tick nudging, 6s no-blur death clips, and Archive hardlink repair to ClipSharp, and upgrade CoachSharp with tray/low-RAM mode, global overlay hotkey, CS2-monitor/DPI-aware overlay with freezetime tips, Nuke/Vertigo `Z`-layer radar splits, spray cadence audio, separate Counter-Strafe mode, and unit tests.

**Architecture:** All daily work happens inside the plain-sandbox folders `C:\dev\CSharpSuite\ClipSharp Prototype\` and `C:\dev\CSharpSuite\CoachSharp Prototype\` after mirroring from the committed `Live\` baselines (preserving legacy test files as reference). A single mirror script (`scripts/sync-core.ps1`) keeps the 8 duplicated Core files byte-identical (modulo namespace) across both standalone repos, while `suite.json` / `suite_coach.json` + named Win32 events handle zero-friction bidirectional discovery, live SQLite refresh, and deep-links without compromising standalone isolation. After every task passes tests, JS syntax checks, and Native AOT `--selftest`, verified diffs are promoted into `* Live\`.

**Tech Stack:** .NET 10, C# Native AOT (`PublishAot=true`, Win64), WebView2, SQLite (`Microsoft.Data.Sqlite`), `System.IO.Compression.GZipStream`, Win32 P/Invoke (`Shell_NotifyIconW`, `RegisterHotKey`, `MonitorFromWindow`, `GetDpiForMonitor`, `CreateHardLinkW`, `K32EmptyWorkingSet`), Vanilla JS/CSS + Web Audio API, xUnit.

**Spec:** [2026-12-20-suite-synergy-and-polish-design.md](file:///C:/dev/CSharpSuite/docs/superpowers/specs/2026-12-20-suite-synergy-and-polish-design.md)

## Global Constraints
- Windows x64, .NET 10, Native AOT (`PublishAot=true`), WebView2 embedded UI (`app.clipsharp.local` / `app.coachsharp.local`).
- Zero new heavy native dependencies; use .NET 10 BCL (`GZipStream`, `SHA256`, `EventWaitHandle`, Win32 P/Invokes).
- Zero git submodules; keep `ClipSharp` (`native-aot`, `upstream` → `paigedjj/cs2-clipper.git`) and `CoachSharp` (`main`) standalone repos.
- Never commit or push unless the user explicitly requests it.
- Never break compatibility with legacy `%LOCALAPPDATA%\CS2Clipper\matches.db`, `settings.json`, or mutex `Local\CS2ClipperNet_SingleInstance`.
- Optional telemetry fields (`z`, `tk`, `hw`) and vault DB columns (`vault_path`, `vault_sha256`, `vault_orig_name`) must default cleanly for older SQLite rows.
- Never hardlink runtime-written mutable CS2 files or live Steam directory files (`CasPoolManager` invariant).
- Overlay must keep `WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_TRANSPARENT | WS_EX_NOACTIVATE | WS_EX_LAYERED`, never cover the CS2 buy menu, and never steal focus.
- Never kill `cs2.exe`; never use double quotes `"` in PowerShell `run_command`; strip loose `*.pdb`/`*.dll` from `dist\`; run `node --check` on every JS edit and `--selftest` after Native AOT publishes.
- Shift Left: write targeted unit tests alongside every Core change and run fast local checks immediately per edit.

## Review Focus
1. **Stale/corrupt `clipsharp_action.json` or `coachsharp_action.json` (>30s old, truncated JSON, or path outside demo archive)** — target app must ignore/delete stale or malformed payloads silently without crashing or loading arbitrary paths outside validated demos. *(Test in Task 4)*
2. **Legacy `MapHeatPoint` JSON rows missing `z`, `tk`, and `hw` mixed with v3 rows in `matches.db`** — deserialization succeeds with `null` defaults; Nuke/Vertigo `Upper`/`Lower` filters exclude `z == null` rows cleanly without throwing while `All` shows them; `Watch Death (6s)` is disabled when `tk == null`. *(Tests in Task 2 & Task 8)*
3. **Demo Vault power-loss / disk-full / corrupt `.tmp.dem.gz` during compression or restore** — original `.dem` is never deleted if SHA-256 verification fails or throws, `.tmp.dem.gz` is cleaned up, and corrupt `.dem.gz` never overwrites an existing `.dem` on restore. *(Test in Task 9)*
4. **Tick nudge on multi-cluster (`AutoCutDeadTime`) highlights producing negative tick, `EndTick > maxTick`, or `StartTick >= EndTick`** — server-side clamping guarantees `0 <= StartTick < EndTick <= maxTick` and preserves interior dead-time segments. *(Test in Task 10)*
5. **Archive Hardlink Health encountering runtime-written mutable files, live Steam folder paths, or files with equal size but different SHA-256** — mutable paths are skipped completely, mismatched SHA-256 files are never hardlinked, and live Steam files are never touched. *(Test in Task 11)*

---

### Task 1: Sync Prototype Sandboxes (Phase 0)

**Files:**
- Backup (scratch): `C:\Users\stefk\.gemini\antigravity\brain\0cccc00e-2549-40d8-af41-39c9ad7463a2\scratch\proto_ref\`
- Replace: `C:\dev\CSharpSuite\ClipSharp Prototype\` (from `ClipSharp Live\`, excluding `.git`, `bin`, `obj`, `dist`)
- Replace: `C:\dev\CSharpSuite\CoachSharp Prototype\` (from `CoachSharp Live\`, excluding `.git`, `bin`, `obj`, `dist`)
- Create: `C:\dev\CSharpSuite\ClipSharp Prototype\SANDBOX.md`
- Create: `C:\dev\CSharpSuite\CoachSharp Prototype\SANDBOX.md`

**Interfaces:**
- Consumes: Committed `ClipSharp Live\` (`172e456`) and `CoachSharp Live\` (`183711d`).
- Produces: Clean renamed `ClipSharp Prototype\` (`ClipSharp.sln`) and `CoachSharp Prototype\` (`CoachSharp.slnx`) plain sandboxes (no stale `.git`), plus saved reference copies of old `CoachingTests.cs` and `GsiRoundCoachTests.cs`.

- [ ] **Step 1: Back up old reference test files from `ClipSharp Prototype`**
  Copy `tests\CS2Clipper.Core.Tests\CoachingTests.cs` and `GsiRoundCoachTests.cs` (if present) into scratch `proto_ref\`.
- [ ] **Step 2: Mirror `Live\` → `Prototype\` cleanly (no `.git`, `bin`, `obj`, `dist`)**
  Remove stale `ClipSharp Prototype\.git` and old `CS2Clipper.*`/`CS2Coach.*` files, mirror both `Live\` directories via `robocopy /MIR /XD .git bin obj dist` (exit code `< 8`).
- [ ] **Step 3: Write `SANDBOX.md` in both Prototype roots**
  One paragraph each: daily dev/test sandbox for CS# Suite; never commit directly; promote verified changes to `* Live\`.
- [ ] **Step 4: Verify baseline builds cleanly**
  Run `dotnet build 'C:\dev\CSharpSuite\ClipSharp Prototype\ClipSharp.sln' --nologo -v minimal` and `dotnet build 'C:\dev\CSharpSuite\CoachSharp Prototype\CoachSharp.slnx' --nologo -v minimal`. Expected: `0 Error(s)`.

---

### Task 2: Core Sync Script, SQLite `busy_timeout`, `MapHeatPoint` (`z`/`tk`/`hw`), and `CoachSharp.Core.Tests`

**Files:**
- Create: `C:\dev\CSharpSuite\scripts\sync-core.ps1`
- Modify: `CoachSharp Prototype\src\CoachSharp.Core\Demos\CoachingModels.cs` (add `Z`, `Tick`)
- Modify: `CoachSharp Prototype\src\CoachSharp.Core\Demos\CoachingTelemetry.cs` (capture `z`, `tk`; bump `MaxHeatPointsPerPlayer` `80` → `180`)
- Modify: `CoachSharp Prototype\src\CoachSharp.Core\Data\MatchLedgerStore.cs` (add `PRAGMA busy_timeout=5000;` inside `Open()`)
- Modify (via sync script): matching 8 files in `ClipSharp Prototype\src\ClipSharp.Core\` (brings `hw`, `z`, `tk`, `busy_timeout` into ClipSharp!)
- Create: `CoachSharp Prototype\tests\CoachSharp.Core.Tests\CoachSharp.Core.Tests.csproj` (add to `CoachSharp.slnx`)
- Create: `CoachSharp Prototype\tests\CoachSharp.Core.Tests\CoreContractTests.cs`
- Create: `ClipSharp Prototype\tests\ClipSharp.Core.Tests\CoreSyncDriftTests.cs` (or check via script invocation)

**Interfaces:**
- Consumes: Task 1 clean Prototype trees + backed-up `proto_ref\` tests.
- Produces:
  - `scripts\sync-core.ps1 -Direction CoachToClip | ClipToCoach | Check` (canonical list of 8 files: `Demos\CoachingModels.cs`, `Demos\CoachingTelemetry.cs`, `Demos\CoachingEngine.cs`, `Demos\DemoAnalyzer.cs`, `Demos\DemoModels.cs`, `Data\MatchLedgerStore.cs`, `Steam\Cs2GsiListener.cs`, `Win32\SteamEnvironment.cs`; rewrites `CoachSharp.Core` ↔ `ClipSharp.Core` namespaces and normalizes line endings on `-Direction Check`).
  - `MapHeatPoint(..., [property: JsonPropertyName("hw")] string? HeldWeapon = null, [property: JsonPropertyName("z")] int? Z = null, [property: JsonPropertyName("tk")] int? Tick = null)`
  - `MatchLedgerStore.Open()` executes `PRAGMA busy_timeout=5000;` on every connection.

- [ ] **Step 1: Write failing tests in `CoachSharp.Core.Tests\CoreContractTests.cs`**
  - `LegacyMapHeatPoint_WithoutOptionalFields_DefaultsCleanly`: deserializes `{"x":100,"y":200,"k":"d","s":2}` → asserts `HeldWeapon == null`, `Z == null`, `Tick == null`.
  - `MapHeatPoint_WithZTickAndHeldWeapon_RoundTrips`: serializes/deserializes with `hw="AK-47"`, `z=-512`, `tk=12345`.
  - `CoachingEngine_EmptyMatchList_ReturnsZeroedReport`: asserts safe empty output.
  - `MatchLedgerStore_BusyTimeoutConfigured`: opens temp SQLite DB, executes `PRAGMA busy_timeout;`, asserts `5000`.
  - Port applicable assertions from `proto_ref\CoachingTests.cs` and `GsiRoundCoachTests.cs` (TTD >= `150ms`, v2-only aggregation, GSI phase transitions).
- [ ] **Step 2: Run `dotnet test` to verify failure (new `z`/`tk`/`busy_timeout` not yet implemented)**
  Run: `dotnet test 'C:\dev\CSharpSuite\CoachSharp Prototype\CoachSharp.slnx' --nologo -v minimal`. Expected: FAIL (compile error on `Z`/`Tick`).
- [ ] **Step 3: Implement `z`/`tk`, `MaxHeatPointsPerPlayer = 180`, and `PRAGMA busy_timeout=5000;`**
  Update `CoachingModels.cs`, `CoachingTelemetry.cs` (all `AddHeatPoint` call sites pass world `pos.Z` and `ctx.GameEvent`/current demo tick), and `MatchLedgerStore.cs` (`Open()` sets `PRAGMA busy_timeout=5000;`).
- [ ] **Step 4: Create `C:\dev\CSharpSuite\scripts\sync-core.ps1` and sync `CoachToClip`**
  Run `sync-core.ps1 -Direction CoachToClip`, then `sync-core.ps1 -Direction Check`. Expected: `CORE_SYNC_OK (8 files identical)`.
- [ ] **Step 5: Verify both test suites pass**
  Run `dotnet test` on `CoachSharp.slnx` and `ClipSharp.sln`. Expected: ALL passing (`0 Failed`), including `ClipSharp.Core.Tests` with zero drift after `hw`/`z`/`tk` sync.

---

### Task 3: Shared Suite Registry, Presence Detectors & Ledger Signal

**Files:**
- Create: `CoachSharp Prototype\src\CoachSharp.App\SuiteBridge.cs`
- Create: `ClipSharp Prototype\src\ClipSharp.App\Services\SuiteBridge.cs`
- Modify: `CoachSharp Prototype\src\CoachSharp.App\ClipperPresenceDetector.cs` (check `suite.json` first + check legacy `%LOCALAPPDATA%\CS2Clipper\`)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\CoachSettings.cs` (add `SuitePointerDto`, `SuiteActionDto` to `CoachJsonContext`)
- Modify: `ClipSharp Prototype\src\ClipSharp.Core\Config\CoreJsonContext.cs` (add `SuitePointerDto`, `SuiteActionDto`)
- Modify: `ClipSharp Prototype\src\ClipSharp.App\Services\ScanService.cs` (signal `Local\CSharpSuite_LedgerUpdated` after scan/sync writes to `matches.db`)

**Interfaces:**
- Consumes: Task 2 `MatchLedgerStore` + `SteamEnvironment.GetAppDataDir()` + `CoachPaths.GetCoachDataDir()`.
- Produces:
  - `SuitePointerDto(string ExePath, int Pid, long UpdatedAtUtc, string Version)`
  - `SuiteActionDto(string Action, string? MatchId = null, string? SteamId64 = null, string? DemoPath = null, int? Round = null, int? Tick = null, long CreatedAtUtc = 0)`
  - `SuiteBridge.WritePointer()` / `ReadPeerPointer()` / `WritePendingAction(SuiteActionDto)` / `TryConsumePendingAction(out SuiteActionDto?)` / `SignalLedgerUpdated()`
  - ClipSharp writes `suite.json` + consumes `clipsharp_action.json` under `SteamEnvironment.GetAppDataDir()`; CoachSharp writes `suite_coach.json` + consumes `coachsharp_action.json` under `CoachPaths.GetCoachDataDir()` and reads ClipSharp's `suite.json` **read-only**.
  - Stale threshold: `30` seconds; malformed/stale files deleted and ignored.

- [ ] **Step 1: Write failing unit tests for `SuiteActionValidator` (Review Focus #1)**
  Test in `CoachSharp.Core.Tests` (and ClipSharp parity):
  - Rejects `SuiteActionDto` older than `30s`.
  - Rejects unknown action strings (only `open_match`, `render_death_clip` allowed).
  - Rejects malformed/truncated JSON cleanly returning `null`.
  - Rejects `demo_path` pointing to non-`.dem` extensions or invalid path traversal (`..`).
- [ ] **Step 2: Run tests to verify failure**
- [ ] **Step 3: Implement `SuiteActionValidator` (in synced Core or thin helper) + `SuiteBridge` in both apps + `ClipperPresenceDetector` legacy `CS2Clipper\` fix + `Local\CSharpSuite_LedgerUpdated` signal**
  Ensure CoachSharp never creates any file or folder inside ClipSharp's AppData directory.
- [ ] **Step 4: Run tests and verify both solutions build cleanly**
  Expected: PASS.

---

### Task 4: Bidirectional Deep-Linking, Post-Match Card & ClipSharp CLI

**Files:**
- Modify: `ClipSharp Prototype\src\ClipSharp.App\Program.cs` (parse `--open-match <id>`, `--demo <path>`, `--render-death --match <id> --steamid <sid64> --round <n> --tick <t>`, bare `<path>.dem`; write `clipsharp_action.json` + signal `Local\ClipSharp_ActionReady` when already running)
- Modify: `ClipSharp Prototype\src\ClipSharp.App\MainWindow.cs` (listen on `Local\ClipSharp_ActionReady` + dispatch initial CLI action after WebView2 ready)
- Modify: `ClipSharp Prototype\src\ClipSharp.App\IpcBridge.cs` (add `suite.coach_status`, `suite.open_coach` routes)
- Modify: `ClipSharp Prototype\src\ClipSharp.App\wwwroot\js\core.js`, `demos.js`, `index.html` (promo banner swaps `"Get CoachSharp"` → `"Open CoachSharp"` when detected; add `"Coach"` button on match rows; handle `suite:open_match` event to filter Demos)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\Program.cs` (parse `--open-match <id>`, write `coachsharp_action.json` + signal `Local\CoachSharp_ActionReady` when already running)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\CoachCompanionWindow.cs` (listen on `Local\CoachSharp_ActionReady` and `Local\CSharpSuite_LedgerUpdated`)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\CoachIpcHandler.cs` (update `OpenInClipperOrGitHub` to pass `--open-match` or `--render-death`; add `coach.death_clip` route)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\wwwroot\js\coach-app.js`, `coach-extra.js` (add **Post-Match Summary Card** toast/drawer on new match ID; add **`Watch Death (6s)`** button in Event Inspector for death dots with `tk != null`, disabled tooltip for legacy `tk == null` rows, showing `~25s cold · ~10s warm`)

**Interfaces:**
- Consumes: Task 3 `SuiteBridge`, `SuiteActionDto`, `Local\CSharpSuite_LedgerUpdated`.
- Produces: End-to-end CoachSharp ↔ ClipSharp deep-linking for `open_match` and `render_death_clip` (actual `"review"` render backend completed in Task 10).

- [ ] **Step 1: Write failing unit tests for CLI argument parser (`CliActionParser.Parse(string[] args)`)**
  Verify `--open-match abc`, `--render-death --match abc --steamid 76561198000000001 --round 7 --tick 12345`, bare `C:\x\y.dem`, and invalid/missing flags returning `null`.
- [ ] **Step 2: Run tests to verify failure**
- [ ] **Step 3: Implement `CliActionParser`, warm-instance wake listeners, ClipSharp Coach banner/row handoff, CoachSharp Post-Match Summary Card, and `Watch Death (6s)` Event Inspector button**
- [ ] **Step 4: Run tests + `node --check` on all modified JS files + build both solutions**
  Expected: `0 Error(s)`, all tests passing, `ALL_JS_OK`.

---

### Task 5: CoachSharp Tray Mode, Low-RAM Idle & Global Overlay Hotkey

**Files:**
- Modify: `CoachSharp Prototype\src\CoachSharp.App\CoachSettings.cs` (add `overlay_hotkey` default `"Ctrl+Alt+O"`, `freezetime_tip_enabled` default `true`)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\CoachCompanionWindow.cs` (add `Shell_NotifyIconW` tray icon + menu: *Open CoachSharp*, *Overlay: On/Off*, *Quit*; `K32EmptyWorkingSet` + WebView2 `MemoryUsageTargetLevel.Low` on hide-to-tray; `RegisterHotKey` for `Ctrl+Alt+O` with graceful conflict status; `X` button stays clean exit)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\CoachIpcHandler.cs` (expose `hotkey_status`, `hotkey_text`, `freezetime_tip_enabled`, `window.tray` IPC route)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\wwwroot\index.html`, `coach-app.js` (add 4th hide-to-tray titlebar button matching ClipSharp; display hotkey status + Freezetime Tip toggle in Live tab)

**Interfaces:**
- Consumes: Existing `CoachCompanionWindow`, `CoachAppSettings`, `CoachOverlayStateDto`.
- Produces: Hide-to-tray background mode keeping GSI + overlay alive, `RegisterHotKey` toggle, and low-RAM trim.

- [ ] **Step 1: Write unit test for hotkey parser (`HotkeyParser.TryParse("Ctrl+Alt+O", out uint mods, out uint vk)`)**
  Test valid (`Ctrl+Alt+O`, `Ctrl+Shift+F9`) and invalid strings (`""`, `"Foo"`).
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `HotkeyParser`, tray icon/menu, `K32EmptyWorkingSet` trim, 4th titlebar button, Live tab UI**
- [ ] **Step 4: Run tests + `node --check` + build `CoachSharp.slnx`**
  Expected: `0 Error(s)`, all tests passing.

---

### Task 6: CS2-Monitor/DPI-Aware Overlay & Freezetime Contextual Tip

**Files:**
- Modify: `CoachSharp Prototype\src\CoachSharp.App\OverlayWindow.cs` (resolve `cs2.exe` main window → `MonitorFromWindow` + `GetMonitorInfoW` + `GetDpiForMonitor`, scale width/padding/fonts by DPI factor, clamp inside work area; compact 1-line muted amber style for freezetime tips)
- Modify: `CoachSharp Prototype\src\CoachSharp.Core\Steam\GsiRoundCoach.cs` (add `FreezetimeTipBuilder` selecting worst losing sightline/discipline leak for active `(map, side)` with `>= 3` deaths/incidents; add `FreezetimeTip` suppression on `live` phase)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\CoachCompanionWindow.cs` (wire `round.phase == "freezetime"` → show tip cached per `(map, team)` from `matches.db`, `round.phase == "live"` → hide immediately)

**Interfaces:**
- Consumes: Task 2 `MatchLedgerStore` + `MapHeatPoint`, Task 5 `FreezetimeTipEnabled`.
- Produces: Monitor/DPI-aware `OverlayWindow.ShowFeedback` & `ShowFreezetimeTip(string text)`, `FreezetimeTipBuilder.Build(IReadOnlyList<PlayerMatchStats> matches, string map, string team)`.

- [ ] **Step 1: Write failing unit tests for `FreezetimeTipBuilder`**
  - Returns `null` when matching `(map, side)` has `< 3` deaths.
  - Returns concise 1-line tip naming zone + K/D when a losing zone has `>= 3` deaths.
  - Hides tip immediately on `round.phase == "live"` transition.
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `FreezetimeTipBuilder`, DPI/monitor-aware `OverlayWindow` scaling, and GSI phase wiring**
- [ ] **Step 4: Run tests + build `CoachSharp.slnx`**
  Expected: `0 Error(s)`, all tests passing.

---

### Task 7: Multi-Level Radar Split (`de_nuke`, `de_vertigo`)

**Files:**
- Create: `CoachSharp Prototype\src\CoachSharp.App\wwwroot\radars\de_nuke_lower.webp` (`1024×1024`, sourced from `MurkyYT/cs2-map-icons` / CS2 depot icons matching existing `de_nuke.webp`)
- Create: `CoachSharp Prototype\src\CoachSharp.App\wwwroot\radars\de_vertigo_lower.webp` (`1024×1024`)
- Modify: `CoachSharp Prototype\THIRD_PARTY_NOTICES.md` (add attribution for lower-level radar images)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\CoachSharp.App.csproj` (ensure new `.webp` files are embedded/copied matching existing radars)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\wwwroot\js\coach-extra.js` (add `lower` image & verified `splitZ` thresholds for `de_nuke` / `de_vertigo`, render `All | Upper | Lower` pill when viewing multi-level map, handle legacy `z == null` tooltip note)

**Interfaces:**
- Consumes: Task 2 `MapHeatPoint.Z` (`z`).
- Produces: Swappable Upper/Lower radar layers with accurate CS2 projection on `de_nuke` and `de_vertigo`.

- [ ] **Step 1: Fetch `de_nuke_lower.webp` and `de_vertigo_lower.webp` and verify CS2 `verticalsections` split heights & projection offsets**
  Confirm exact `pos_x`, `pos_y`, `scale`, and `AltitudeMax`/`AltitudeMin` from Valve's `overviews/*.txt` / `MurkyYT/cs2-map-icons` metadata.
- [ ] **Step 2: Embed `.webp` assets + update `THIRD_PARTY_NOTICES.md`**
- [ ] **Step 3: Implement `All | Upper | Lower` filter + radar swap + legacy `z == null` exclusion tooltip in `coach-extra.js`**
- [ ] **Step 4: Run `node --check coach-extra.js` + build `CoachSharp.slnx`**
  Verify both `lower` images resolve inside embedded WebView2 resources.

---

### Task 8: 2D Spray Trainer Cadence Audio & Separate Counter-Strafe Mode

**Files:**
- Modify: `CoachSharp Prototype\src\CoachSharp.App\wwwroot\js\spray.js` (add Web Audio synthesized RPM shot-cadence tick + mute toggle persisted in `localStorage`, default **On**; add 3rd tab pill `Counter-Strafe` inside `.spray-mode-switch` implementing `A`/`D` hold → release/counter-tap → M1 velocity bar using CS2 ground friction curve, green at `<= 34%` max weapon speed, rolling average, last-10 sparkline, best streak)
- Modify: `CoachSharp Prototype\src\CoachSharp.App\wwwroot\coach-layout.css` (compact responsive styling matching existing `.spray-*` tokens)

**Interfaces:**
- Consumes: Existing `.spray-mode-switch` and `spray.js` state.
- Produces: Audio-assisted 2D spray training + standalone `Counter-Strafe` mode (`data-spray-mode="strafe"`).

- [ ] **Step 1: Implement shot-cadence Web Audio synthesizer + mute toggle in `spray.js`**
- [ ] **Step 2: Implement separate `Counter-Strafe` tab (`data-spray-mode="strafe"`) with CS2 velocity physics, accuracy zone indicator (`<= 34%`), last-10 sparkline, and streak counter**
- [ ] **Step 3: Run `node --check` on `spray.js` + build `CoachSharp.slnx`**
  Expected: `ALL_JS_OK`, `0 Error(s)`.

---

### Task 9: ClipSharp Opt-In Lossless Demo Vault

**Files:**
- Modify: `CoachSharp Prototype\src\ClipSharp.Core\Data\MatchLedgerStore.cs` (add idempotent `ALTER TABLE matches ADD COLUMN` for `vault_path TEXT`, `vault_sha256 TEXT`, `vault_orig_name TEXT`; helper methods `SetVaultInfo`, `ClearVaultInfo`, `ListVaultedMatches`) — re-sync via `sync-core.ps1 -Direction ClipToCoach`!
- Modify: `CoachSharp Prototype\src\ClipSharp.Core\Config\AppSettings.cs` (add `vault_instead_of_delete` default `false`)
- Create: `ClipSharp Prototype\src\ClipSharp.Core\Archive\DemoVaultService.cs`
- Modify: `ClipSharp Prototype\src\ClipSharp.App\IpcBridge.cs` (add `vault.list`, `vault.compress`, `vault.compress_bulk`, `vault.restore`)
- Modify: `ClipSharp Prototype\src\ClipSharp.App\wwwroot\index.html`, `js\archive.js`, `js\demos.js`, `js\settings.js` (Vault section inside Archive with count chip; single-click **Vault** on match rows; bulk **Vault Non-Highlights** confirmation modal showing count, current GB, estimated `~72%` GB; Settings toggle **"Vault instead of delete"**, default **Off**)

**Interfaces:**
- Consumes: Task 2 `MatchLedgerStore`, `CasPoolManager.DefaultArchiveRoot(csgoDir)`.
- Produces:
  - `DemoVaultService.VaultAsync(string matchId, string demPath, int protocol, CancellationToken ct) -> Task<VaultEntry>` (streams to `.tmp.dem.gz` via `GZipStream(CompressionLevel.Optimal)`, computes source SHA-256, decompress-verifies `.tmp.dem.gz` SHA-256 + length, atomically renames to `<ArchiveRoot>\vault\<proto>\<match_id>.dem.gz`, records DB columns, **only then** deletes raw `.dem`).
  - `DemoVaultService.RestoreAsync(string matchId, string targetDir, CancellationToken ct) -> Task<string>` (verifies SHA-256 before replacing/moving to `vault_orig_name`, preserves `.dem.gz` on corruption).

- [ ] **Step 1: Write failing tests in `ClipSharp.Core.Tests\DemoVaultTests.cs` (Review Focus #3)**
  - `VaultAndRestore_RoundTripsByteExact`.
  - `Vault_WhenVerifyFailsOrCorruptTemp_PreservesOriginalDemoAndCleansTmp`.
  - `Restore_WhenArchiveCorrupt_FailsWithoutOverwritingExistingDemo`.
  - `MatchLedgerStore_VaultColumns_PreserveDiscardedStatusQueries`.
- [ ] **Step 2: Run tests to verify failure**
- [ ] **Step 3: Implement DB columns, `DemoVaultService`, `sync-core.ps1 -Direction ClipToCoach`, IPC routes, and Archive Vault UI + Settings toggle**
- [ ] **Step 4: Run tests (both solutions) + `node --check` on modified JS files**
  Expected: ALL passing, `CORE_SYNC_OK`, `ALL_JS_OK`.

---

### Task 10: Per-Clip Start/End Tick Nudge & 6s No-Blur `"review"` Death Clips

**Files:**
- Modify: `ClipSharp Prototype\src\ClipSharp.Core\Config\VariantDefinitions.cs` (add `"review"` variant: no blur, keeps current `RenderRes`/`Stretch`)
- Modify: `ClipSharp Prototype\src\ClipSharp.Core\Config\AppSettings.cs` (or state store `highlight_nudges` dictionary: `Dictionary<string, HighlightNudge>` with `PreDeltaS`, `PostDeltaS` clamped `[-10.0, +15.0]`)
- Modify: `ClipSharp Prototype\src\ClipSharp.Core\Demos\DemoAnalyzer.cs` (add pure helper `ApplyHighlightNudge(HighlightItem h, double preDeltaS, double postDeltaS, int maxTick)` adjusting `Segments[0].StartTick` / `Segments[^1].EndTick` and `StartTick`/`EndTick`, clamped `[0, maxTick]`, guaranteeing `StartTick < EndTick`)
- Modify: `ClipSharp Prototype\src\ClipSharp.App\Services\RenderService.cs` (apply saved nudges server-side; add `StartDeathClipAsync(SuiteActionDto action)` validating `match_id`, `steamid64`, `round`, `tick` server-side — re-parsing demo / auto-restoring from Vault if needed, returning clear error if foreign `cs2.exe` or active batch is running)
- Modify: `ClipSharp Prototype\src\ClipSharp.App\IpcBridge.cs` & `wwwroot\js\demos.js` (inline `Pre -2s / +2s`, `Post -2s / +2s` controls + live duration preview per highlight row; `highlight.set_nudge` route)

**Interfaces:**
- Consumes: Task 4 `render_death_clip` action, Task 9 `DemoVaultService.RestoreAsync`.
- Produces: `"review"` variant in `VariantDefinitions.All`, `ApplyHighlightNudge`, `RenderService.StartDeathClipAsync`.

- [ ] **Step 1: Write failing tests in `ClipSharp.Core.Tests\HighlightNudgeAndReviewTests.cs` (Review Focus #4)**
  - `ApplyHighlightNudge_MultiCluster_AdjustsOuterSegmentsAndPreservesCuts`.
  - `ApplyHighlightNudge_ClampsToZeroAndMaxTickAndPreventsInversion`.
  - `ReviewVariant_DisablesBlurWithoutChangingResolution`.
- [ ] **Step 2: Run tests to verify failure**
- [ ] **Step 3: Implement `"review"` variant, `ApplyHighlightNudge`, persisted `highlight_nudges`, `StartDeathClipAsync`, and Demos inline nudge UI**
- [ ] **Step 4: Run tests (sync `DemoAnalyzer.cs` via `sync-core.ps1 -Direction ClipToCoach`!) + `node --check demos.js`**
  Expected: ALL passing, `CORE_SYNC_OK`.

---

### Task 11: Archive Hardlink Health & Safe Repair (ClipSharp)

**Files:**
- Create: `ClipSharp Prototype\src\ClipSharp.Core\Archive\ArchiveHealthService.cs`
- Modify: `ClipSharp Prototype\src\ClipSharp.App\IpcBridge.cs` (add `archive.health.scan`, `archive.health.repair`, `archive.move_same_volume`)
- Modify: `ClipSharp Prototype\src\ClipSharp.App\wwwroot\index.html`, `js\archive.js` (Health card showing Logical / Unique On-Disk / Saved / Reclaimable GiB, **Scan Health**, **Repair Hardlinks**, **Move Archive** same-volume rename or cross-volume command hint)

**Interfaces:**
- Consumes: Existing `CasPoolManager` mutable-file filter & `NativeMethods.CreateHardLinkOrThrow` / `GetHardLinkCount`.
- Produces:
  - `ArchiveHealthService.ScanAsync(string archiveRoot, CancellationToken ct, IProgress<...>?) -> Task<ArchiveHealthReport>` (scans `anchors\*` + `pool\*`, includes `overlays\` read-only totals).
  - `ArchiveHealthService.RepairAsync(string archiveRoot, CancellationToken ct, IProgress<...>?) -> Task<ArchiveRepairResult>` (enforces non-mutable exclusion list, never touches live Steam folder, atomic temp hardlink + `File.Move` replace only on identical SHA-256).
  - `MoveArchiveSameVolume(string src, string dst)` (refuses cross-volume, refuses when CS2/scans/Vault jobs are active; updates `settings.json`).

- [ ] **Step 1: Write failing tests in `ClipSharp.Core.Tests\ArchiveHealthTests.cs` (Review Focus #5)**
  - `ScanAndRepair_IdenticalNonMutableFiles_CollapsesInodesAndReportsSavedBytes`.
  - `Repair_SameSizeDifferentSha256_LeavesFilesSeparate`.
  - `Repair_MutableRuntimeFile_IsSkipped`.
  - `MoveSameVolume_RejectsCrossVolumeOrMissingParent`.
- [ ] **Step 2: Run tests to verify failure**
- [ ] **Step 3: Implement `ArchiveHealthService`, IPC routes, and Archive Health UI**
- [ ] **Step 4: Run tests + `node --check archive.js` + `ClipSharp.sln` build**
  Expected: ALL passing, `ALL_JS_OK`.

---

### Task 12: End-to-End Prototype Verification & Promotion to `Live\`

**Files:**
- Promote verified source trees: `ClipSharp Prototype\` → `ClipSharp Live\` and `CoachSharp Prototype\` → `CoachSharp Live\` (preserving `Live\.git`, excluding `SANDBOX.md`, `bin`, `obj`, `dist`).
- Update `C:\dev\CSharpSuite\MEMORY.md` with new test counts, SHA-256 hashes, and synergy invariants.

- [ ] **Step 1: Run `sync-core.ps1 -Direction Check` in both Prototype and Live**
  Expected: `CORE_SYNC_OK (8 files identical)`.
- [ ] **Step 2: Run full test suites (`ClipSharp.sln` + `CoachSharp.slnx`) and `node --check` on every modified JS file**
  Expected: `0 Failed`, `ALL_JS_OK`.
- [ ] **Step 3: Publish Native AOT binaries for both Live apps and strip loose `*.pdb`/`*.dll`**
  - `ClipSharp Live`: `dotnet publish src\ClipSharp.App\ClipSharp.App.csproj -c Release -r win-x64 -p:PublishAot=true --nologo -o dist\ClipSharp` + update `SHA256SUMS.txt`.
  - `CoachSharp Live`: `dotnet publish src\CoachSharp.App\CoachSharp.App.csproj -c Release -r win-x64 -p:PublishAot=true --nologo -o dist\CoachSharp` + update `SHA256SUMS.txt`.
- [ ] **Step 4: Run `--selftest` / `--selftest-demo` on both compiled Native AOT exes**
  - `CoachSharp.exe --selftest` → `COACH_SELFTEST_OK`.
  - `ClipSharp.exe --selftest-demo <sample .dem>` → `SELFTEST_OK`.
- [ ] **Step 5: Update `MEMORY.md` and report summary** (no git commit/push unless explicitly requested).

---

## Self-Review Check
- **Spec coverage:** Phase 0 (Task 1), Core sync (Task 2), SQLite `busy_timeout` (Task 2), `z`/`tk`/`hw` + `MaxHeatPointsPerPlayer=180` (Task 2), `CoachSharp.Core.Tests` (Task 2), `suite.json` / `suite_coach.json` isolation + legacy `CS2Clipper\` fix + `Local\CSharpSuite_LedgerUpdated` (Task 3), CLI + deep-links + Post-Match card + Coach banner/row handoff (Task 4), Tray + low-RAM + `Ctrl+Alt+O` (Task 5), CS2-monitor/DPI overlay + freezetime tip (Task 6), Nuke/Vertigo lower radar webps + `All|Upper|Lower` (Task 7), Spray audio + separate Counter-Strafe (Task 8), Demo Vault `.dem.gz` + Settings toggle + Archive UI (Task 9), Tick nudge + `"review"` 6s death clips (Task 10), Archive hardlink health/repair + same-volume move (Task 11), Promotion + AOT selftests + `MEMORY.md` (Task 12).
- **Review Focus:** All 5 uncovered input/failure classes pinned to tests in Tasks 2, 3, 9, 10, 11.
- **Type consistency:** `MapHeatPoint` (`hw`/`z`/`tk`), `SuitePointerDto`, `SuiteActionDto`, `DemoVaultService.VaultAsync`/`RestoreAsync`, `ApplyHighlightNudge`, `FreezetimeTipBuilder`, `ArchiveHealthService.ScanAsync`/`RepairAsync` match across all tasks.
- **Wait-gate / Standing rule:** Zero `git commit` or `git push` steps included.
