<div align="center">
  <h1>CS# Suite</h1>
  <p><strong>Two Counter-Strike 2 desktop apps for Windows and Linux that share one demo archive and one SQLite database.</strong></p>
  <p>
    <img src="https://img.shields.io/badge/platform-Windows%20x64%20%7C%20Linux%20x64-1f2937?style=flat-square&labelColor=0b0e14" alt="Platforms" />
    <img src="https://img.shields.io/badge/ui-Avalonia%20Skia-f59e0b?style=flat-square&labelColor=0b0e14" alt="UI" />
    <img src="https://img.shields.io/badge/build-.NET%2010%20Native%20AOT-f59e0b?style=flat-square&labelColor=0b0e14" alt="Build" />
    <img src="https://img.shields.io/badge/runtime-none-10b981?style=flat-square&labelColor=0b0e14" alt="Runtime" />
    <img src="https://img.shields.io/badge/footprint-%3C20%20MB%20%7C%20~60--90%20MB%20RAM-10b981?style=flat-square&labelColor=0b0e14" alt="Footprint" />
    <img src="https://img.shields.io/badge/tests-1282%20passing-38bdf8?style=flat-square&labelColor=0b0e14" alt="Tests" />
    <img src="https://img.shields.io/badge/license-MIT-94a3b8?style=flat-square&labelColor=0b0e14" alt="License" />
  </p>
  <p>
    <img src="https://img.shields.io/badge/game-Counter--Strike%202-f59e0b?style=flat-square&labelColor=0b0e14&logo=counterstrike&logoColor=white" alt="game: Counter-Strike 2" />
    <img src="https://img.shields.io/badge/.NET-10-38bdf8?style=flat-square&labelColor=0b0e14&logo=dotnet&logoColor=white" alt=".NET: 10" />
    <img src="https://img.shields.io/badge/Linux-Avalonia-94a3b8?style=flat-square&labelColor=0b0e14&logo=linux&logoColor=white" alt="Linux: Avalonia" />
    <img src="https://img.shields.io/badge/database-SQLite-38bdf8?style=flat-square&labelColor=0b0e14&logo=sqlite&logoColor=white" alt="database: SQLite" />
    <img src="https://img.shields.io/badge/processing-on%20your%20PC-10b981?style=flat-square&labelColor=0b0e14" alt="processing: on your PC" />
    <img src="https://img.shields.io/badge/telemetry-none-10b981?style=flat-square&labelColor=0b0e14" alt="telemetry: none" />
  </p>
</div>

<p align="center">
  Download a single binary and run it. Both apps compile with .NET 10 Native AOT, so you do not need Python, Node, or a .NET runtime installed. The classic Windows WebView2 editions ship alongside smaller cross-platform Avalonia + Skia builds for Windows (`<20 MB` standalone EXE, `~11-12 MB` zipped) and Linux (`linux-x64`, `.tar.zst` on CI).
</p>

<p align="center">
  <img src="docs/banner.png" alt="CS# Suite diagonal split showing ClipSharp Demos on the left and CoachSharp Nuke Lower radar on the right" width="100%" />
</p>

<p align="center">
  <img src="docs/screenshots/app-clipsharp.png" alt="ClipSharp Demos list with highlights and the render bar" width="49%" />
  <img src="docs/screenshots/app-coachsharp.png" alt="CoachSharp Home with scores, trends and drills" width="49%" />
</p>
<p align="center"><sub>ClipSharp (left) and CoachSharp (right), shown with sample data.</sub></p>

<p align="center">
  <img src="docs/screenshots/app-overlay.png" alt="CoachSharp overlay panels beside the CS2 scoreboard" width="100%" />
</p>
<p align="center"><sub>CoachSharp's in-game overlay, drawn onto a CS2 screenshot with players blurred.</sub></p>

---

## Repositories

| App | Repository | What it does | Windows AOT (Avalonia) | Tests |
| --- | --- | --- | --- | --- |
| [**ClipSharp**](https://github.com/irinikoni/ClipSharp) | `irinikoni/ClipSharp` (`native-aot`, fork of `paigedjj/cs2-clipper`) | Scans CS2 demos, pulls matchmaking games from Steam, renders POV highlights, compresses old demos into a `.dem.gz` vault, and deduplicates older CS2 builds with NTFS hardlinks | `17.77 MB` (`10.98 MB` zip) | `360` passing (`313` Core + `47` App) |
| [**CoachSharp**](https://github.com/irinikoni/CoachSharp) | `irinikoni/CoachSharp` (`main`) | Reviews match stats offline with result-aware roles, H1/H2 splits, session rollups, Utility Belt audits, SVG smoke lineups, Source 2 drills, `1024x1024` multi-level radars, a shot-by-shot hit and miss review, and a DPI-aware GSI overlay | `19.12 MB` (`11.75 MB` zip) | `922` passing (`911` C# + `11` JS) |

---

## Cross-platform architecture (Avalonia + Skia)
Both apps now have parallel **Avalonia 11.2.7 + Skia** builds targeting **`win-x64`** and **`linux-x64`** with no browser subprocesses:
- **Shared Core (`net10.0`):** Registry calls are guarded with `OperatingSystem.IsWindows()`, Linux Steam paths (`~/.local/share/Steam`, `~/.steam/*`, Flatpak) and `bin/linuxsteamrt64/cs2` are detected automatically, and `SecretStore` falls back from Windows DPAPI to `0600` POSIX permissions on Linux.
- **Single-EXE Windows extraction:** On `win-x64`, `CoachSharp.exe` embeds its 4 native DLLs in a solid LZMA pack (`5.25 MB`) and `ClipSharp.exe` embeds them with Brotli (`5.56 MB`). Both extract once into a shared `%LOCALAPPDATA%\CSharpSuite\native\win-x64\` directory with a version stamp fast-path so repeat launches allocate zero decompression RAM.
- **Low-RAM runtime:** Running without WebView2 keeps the desktop shell in a single `~50-90 MB` process instead of multiple Edge processes.
- **Platform boundaries:** CoachSharp's click-through Win32 GDI overlay and ClipSharp's automated CS2 video capture stay Windows-only.

---

## How they work together
You can run either app by itself. Put both on the same machine and they wire up automatically.

They share one SQLite ledger (`matches.db`) under `%LOCALAPPDATA%\ClipSharp\` (or `%LOCALAPPDATA%\CS2Clipper\` on older Windows installs, `~/.local/share/ClipSharp/` on Linux) using `WAL` mode and a 5-second `busy_timeout` so scans and reads never step on each other. When ClipSharp is open, CoachSharp pauses its own demo watcher and waits for `Local\CSharpSuite_LedgerUpdated` instead. From a ClipSharp match row you can open that game straight in CoachSharp, and from any death dot on a CoachSharp radar you can queue a 5-second no-blur review clip in ClipSharp even if the demo was archived into the `.dem.gz` vault.

---

## Keeping shared code in sync
Both repos stay standalone with no git submodules. Nine Core files (`CoachingModels.cs`, `CoachingTelemetry.cs`, `CoachingEngine.cs`, `DemoAnalyzer.cs`, `DemoModels.cs`, `MatchLedgerStore.cs`, `Cs2GsiListener.cs`, `SuiteProtocol.cs`, and `SteamEnvironment.cs`) are mirrored by `scripts/sync-core.ps1`, which swaps `CoachSharp.Core` and `ClipSharp.Core` namespaces and fails the check if a single byte drifts.

---

## Safety and privacy
Everything runs locally with no analytics or crash uploads. CoachSharp's in-game overlay is a click-through Win32 GDI window fed solely by Valve's official local Game State Integration endpoint on `127.0.0.1:30078`. It never injects DLLs, hooks DirectX or Vulkan, or reads `cs2.exe` memory. ClipSharp launches CS2 with `-insecure` only when recording local replays and backs up `cs2_video.txt` before changing a single video setting.
