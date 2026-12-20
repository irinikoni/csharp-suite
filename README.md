# CS# Suite

Two standalone **Native AOT Win64** Counter-Strike 2 desktop apps. No Python, Node, or .NET runtime required for end users.

## Recommended GitHub Repo Topology
| Repo | Slug | Type | Local Folder |
| --- | --- | --- | --- |
| **CS# Suite** (hub) | `csharp-suite` | Overview README linking both apps | `C:\dev\CSharpSuite\` |
| **ClipSharp** | `ClipSharp` | Fork of `paigedjj/cs2-clipper` (`native-aot` branch, remote `upstream`) | `C:\dev\CSharpSuite\ClipSharp Live\` |
| **CoachSharp** | `CoachSharp` | Standalone repository (`main` branch) | `C:\dev\CSharpSuite\CoachSharp Live\` |

> Daily work happens in `ClipSharp Prototype\` and `CoachSharp Prototype\`; verified builds promote into `* Live\`.

## Live Executables
- **ClipSharp:** `ClipSharp Live\dist\ClipSharp\ClipSharp.exe` (`24.74 MB`, `232/232` tests passing)
  - SHA-256: `a0b59899f8b128e7a7110ac93fe608e9debdaeee31805b5b8d9d3bfaf2902852`
- **CoachSharp:** `CoachSharp Live\dist\CoachSharp\CoachSharp.exe` (`19.85 MB`, `COACH_SELFTEST_OK`)
  - SHA-256: `cfe53f96ab433e521056f73763ac053606bf112ac9f6cb257c929b9bca7da4cd`

## Publish to GitHub (when ready)
1. **Fork** `https://github.com/paigedjj/cs2-clipper` on GitHub and rename the fork to `ClipSharp` (or keep `cs2-clipper` under a `csharp-suite` org).
2. **Create** two empty repos: `CoachSharp` and `csharp-suite`.
3. Attach remotes & push:
```powershell
# ClipSharp Live (upstream already points to paigedjj/cs2-clipper.git)
cd "C:\dev\CSharpSuite\ClipSharp Live"
git remote add origin https://github.com/<your-user>/ClipSharp.git
git add -A
git commit -m "Rename internals to ClipSharp (Native AOT Win64)"
git push -u origin native-aot

# CoachSharp Live
cd "C:\dev\CSharpSuite\CoachSharp Live"
git remote add origin https://github.com/<your-user>/CoachSharp.git
git add -A
git commit -m "Rename internals to CoachSharp + 1024x1024 radars + release docs"
git push -u origin main
```

See [MEMORY.md](MEMORY.md) for full architecture, telemetry notes, and completed milestones.
