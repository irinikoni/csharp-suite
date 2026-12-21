<div align="center">
  <h1>CS# Suite</h1>
  <p><strong>Two standalone Native AOT Win64 Counter-Strike 2 apps sharing one local demo archive and SQLite ledger.</strong></p>
  <p>
    <img src="https://img.shields.io/badge/platform-Windows%20x64-1f2937?style=flat-square&labelColor=0b0e14" alt="Platform" />
    <img src="https://img.shields.io/badge/build-.NET%2010%20Native%20AOT-f59e0b?style=flat-square&labelColor=0b0e14" alt="Build" />
    <img src="https://img.shields.io/badge/runtime-none-10b981?style=flat-square&labelColor=0b0e14" alt="Runtime" />
    <img src="https://img.shields.io/badge/tests-889%20passing-38bdf8?style=flat-square&labelColor=0b0e14" alt="Tests" />
    <img src="https://img.shields.io/badge/license-MIT-94a3b8?style=flat-square&labelColor=0b0e14" alt="License" />
  </p>
</div>

<p align="center">
  No Python, Node, or .NET runtime required for end users. Each app ships as a single Win64 executable with embedded WebView2 UI, offline fonts, and 53 CS2 Panorama SVG icons.
</p>

<p align="center">
  <img src="docs/banner.png" alt="CS# Suite diagonal split preview showing ClipSharp Demos and CoachSharp Home" width="100%" />
</p>

---

## Repositories

| App | Repository | Focus | EXE Size | Tests |
| --- | --- | --- | --- | --- |
| [**ClipSharp**](https://github.com/irinikoni/ClipSharp) | `irinikoni/ClipSharp` (`native-aot`, fork of `paigedjj/cs2-clipper`) | Demo scanning, Steam sync, highlight triage, POV clip rendering, lossless `.dem.gz` Demo Vault, and multi-build NTFS hardlink archives | `25.2 MB` | `345` passing (`307` Core + `38` App) |
| [**CoachSharp**](https://github.com/irinikoni/CoachSharp) | `irinikoni/CoachSharp` (`main`) | Offline match coaching, 2D spray/strafe/peek/entry trainers (Source 2 movement + Premier/Faceit ranks), `1024x1024` multi-level radars, and VAC-safe DPI-aware GSI overlay | `20.4 MB` | `544` passing (`535` C# + `9` JS) |

---

## How They Work Together
Both apps run independently, and connect automatically when installed on the same PC:

- **Shared SQLite ledger (`matches.db`):** Both apps read and update the same local match history under `%LOCALAPPDATA%\ClipSharp\` (or legacy `%LOCALAPPDATA%\CS2Clipper\`) with `WAL` mode and `PRAGMA busy_timeout=5000`.
- **Automatic watcher handoff:** CoachSharp pauses its standalone demo watcher whenever ClipSharp is running, and refreshes live when ClipSharp signals `Local\CSharpSuite_LedgerUpdated`.
- **Bidirectional deep-linking:**
  - Jump from any ClipSharp highlight row to that match in **CoachSharp**.
  - Jump from CoachSharp's Match Review Drawer or Maps Event Inspector straight into **ClipSharp**, including one-click **5s no-blur death clips** (auto-restoring vaulted `.dem.gz` files when needed).
- **Standalone isolation:** CoachSharp stores its own settings and backups under `%LOCALAPPDATA%\CoachSharp\` and reads ClipSharp's pointer (`suite.json`) read-only.

---

## Latest Verified Binaries

| Binary | Size | SHA-256 | Verification |
| --- | --- | --- | --- |
| `ClipSharp.exe` | `26,445,824` B (`25.22 MB`) | `318e1995c81e1d0c8cad524b0b812ca8452ce0ba0e858d6e1042b9f6e35e9afc` | `SELFTEST_OK` (`de_dust2`, proto `14137`) |
| `CoachSharp.exe` | `21,425,664` B (`20.43 MB`) | `2514c215913efa9074f294acc63dbbb8a35c24da30d0c6b4c0e60b35f96b3afc` | `COACH_SELFTEST_OK`, `VIEWPORT_AUDIT_OK` (10 viewports) |

---

## Shared Core Sync
The two standalone repos share 9 canonical Core source files (`CoachingModels.cs`, `CoachingTelemetry.cs`, `CoachingEngine.cs`, `DemoAnalyzer.cs`, `DemoModels.cs`, `MatchLedgerStore.cs`, `Cs2GsiListener.cs`, `SuiteProtocol.cs`, `SteamEnvironment.cs`) without git submodules. `scripts/sync-core.ps1` normalizes namespaces (`CoachSharp.Core` / `ClipSharp.Core`) and enforces byte-level parity (`CORE_SYNC_OK (9 files identical)`).

---

## Safety & Privacy
- **100% local and offline by default:** Zero analytics, zero cloud uploads.
- **VAC-safe by design:** CoachSharp's overlay is a click-through external GDI window driven only by Valve's official local Game State Integration HTTP feed (`127.0.0.1:30078`). Zero memory reading, zero DLL injection, zero DirectX/Vulkan hooks.
- **Offline demo playback:** ClipSharp launches CS2 with `-insecure` strictly for local clip recording and backs up `cs2_video.txt` before touching settings.
