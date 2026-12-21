<div align="center">
  <h1>CS# Suite</h1>
  <p><strong>Two Windows Counter-Strike 2 apps that share one demo archive and one SQLite database.</strong></p>
  <p>
    <img src="https://img.shields.io/badge/platform-Windows%20x64-1f2937?style=flat-square&labelColor=0b0e14" alt="Platform" />
    <img src="https://img.shields.io/badge/build-.NET%2010%20Native%20AOT-f59e0b?style=flat-square&labelColor=0b0e14" alt="Build" />
    <img src="https://img.shields.io/badge/runtime-none-10b981?style=flat-square&labelColor=0b0e14" alt="Runtime" />
    <img src="https://img.shields.io/badge/tests-889%20passing-38bdf8?style=flat-square&labelColor=0b0e14" alt="Tests" />
    <img src="https://img.shields.io/badge/license-MIT-94a3b8?style=flat-square&labelColor=0b0e14" alt="License" />
  </p>
</div>

<p align="center">
  Download an exe and run it. Each app is compiled with .NET 10 Native AOT, so you do not need Python, Node, or a .NET runtime installed. Fonts, WebView2 UI, and all 53 CS2 Panorama icons live inside the binary.
</p>

<p align="center">
  <img src="docs/banner.png" alt="CS# Suite diagonal split showing ClipSharp Demos on the left and CoachSharp Nuke Lower radar on the right" width="100%" />
</p>

---

## Repositories

| App | Repository | What it does | EXE Size | Tests |
| --- | --- | --- | --- | --- |
| [**ClipSharp**](https://github.com/irinikoni/ClipSharp) | `irinikoni/ClipSharp` (`native-aot`, fork of `paigedjj/cs2-clipper`) | Scans CS2 demos, pulls matchmaking games from Steam, renders POV highlights, compresses old demos into a `.dem.gz` vault, and deduplicates older CS2 builds with NTFS hardlinks | `25.2 MB` | `345` passing (`307` Core + `38` App) |
| [**CoachSharp**](https://github.com/irinikoni/CoachSharp) | `irinikoni/CoachSharp` (`main`) | Reviews match stats offline, runs spray/strafe/peek/entry drills with Source 2 movement and Premier/Faceit benchmarks, plots kills on `1024x1024` multi-level radars, and draws a DPI-aware GSI overlay | `20.4 MB` | `544` passing (`535` C# + `9` JS) |

---

## How they work together
You can run either app by itself. Put both on the same machine and they wire up automatically.

They share one SQLite ledger (`matches.db`) under `%LOCALAPPDATA%\ClipSharp\` (or `%LOCALAPPDATA%\CS2Clipper\` on older installs) using `WAL` mode and a 5-second `busy_timeout` so scans and reads never step on each other. When ClipSharp is open, CoachSharp pauses its own demo watcher and waits for `Local\CSharpSuite_LedgerUpdated` instead. From a ClipSharp match row you can open that game straight in CoachSharp, and from any death dot on a CoachSharp radar you can queue a 5-second no-blur review clip in ClipSharp even if the demo was archived into the `.dem.gz` vault. CoachSharp keeps its own settings and backups under `%LOCALAPPDATA%\CoachSharp\` and treats ClipSharp's `suite.json` as read-only.

---

## Latest verified builds

| Binary | Size | SHA-256 | Verification |
| --- | --- | --- | --- |
| `ClipSharp.exe` | `26,445,824` B (`25.22 MB`) | `318e1995c81e1d0c8cad524b0b812ca8452ce0ba0e858d6e1042b9f6e35e9afc` | `SELFTEST_OK` (`de_dust2`, proto `14137`) |
| `CoachSharp.exe` | `21,425,664` B (`20.43 MB`) | `2514c215913efa9074f294acc63dbbb8a35c24da30d0c6b4c0e60b35f96b3afc` | `COACH_SELFTEST_OK`, `VIEWPORT_AUDIT_OK` (10 viewports) |

---

## Keeping shared code in sync
Both repos stay standalone with no git submodules. Nine Core files (`CoachingModels.cs`, `CoachingTelemetry.cs`, `CoachingEngine.cs`, `DemoAnalyzer.cs`, `DemoModels.cs`, `MatchLedgerStore.cs`, `Cs2GsiListener.cs`, `SuiteProtocol.cs`, and `SteamEnvironment.cs`) are mirrored by `scripts/sync-core.ps1`, which swaps `CoachSharp.Core` and `ClipSharp.Core` namespaces and fails the check if a single byte drifts.

---

## Safety and privacy
Everything runs locally with no analytics or crash uploads. CoachSharp's in-game overlay is a click-through Win32 GDI window fed solely by Valve's official local Game State Integration endpoint on `127.0.0.1:30078`. It never injects DLLs, hooks DirectX or Vulkan, or reads `cs2.exe` memory. ClipSharp launches CS2 with `-insecure` only when recording local replays and backs up `cs2_video.txt` before changing a single video setting.
