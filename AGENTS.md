# CSharp Suite Agent Rules

1. Read `MEMORY.md` in this folder before making cross-app or telemetry changes.
2. **Prototype → Live workflow**: Develop and test daily changes in `ClipSharp Prototype\` or `CoachSharp Prototype\`. Only promote verified changes into `ClipSharp Live\` or `CoachSharp Live\`.
3. **No git commits or pushes by default**: Only commit or push when the user explicitly asks. Keep `upstream` in `ClipSharp Live\` pointing to `https://github.com/paigedjj/cs2-clipper.git` (`native-aot` branch).
4. **Shared data invariants**: Never break compatibility with `%LOCALAPPDATA%\CS2Clipper\matches.db`, `settings.json`, or mutex `Local\CS2ClipperNet_SingleInstance`. Optional telemetry fields on `MapHeatPoint`/`PlayerMatchStats` must default cleanly for older SQLite rows.
5. **Safety**: Never kill `cs2.exe`. Verify JS edits with `node --check` and run `--selftest` after Native AOT publishes. Strip loose `*.pdb` and `*.dll` from `dist\`.
