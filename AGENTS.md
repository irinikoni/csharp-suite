# CSharp Suite Agent Rules

1. Read `MEMORY.md` in this folder before making cross-app or telemetry changes.
2. **Prototype → Live workflow**: Develop and test daily changes in `ClipSharp Prototype\` or `CoachSharp Prototype\`. Only promote verified changes into `ClipSharp Live\` or `CoachSharp Live\`.
3. **No git commits or pushes by default**: Only commit or push when the user explicitly asks. Keep `upstream` in `ClipSharp Live\` pointing to `https://github.com/paigedjj/cs2-clipper.git` (`native-aot` branch).
4. **Shared data invariants**: Never break compatibility with `%LOCALAPPDATA%\CS2Clipper\matches.db`, `settings.json`, or mutex `Local\CS2ClipperNet_SingleInstance`. Optional telemetry fields on `MapHeatPoint`/`PlayerMatchStats` must default cleanly for older SQLite rows.
5. **Safety**: Never kill `cs2.exe`. Verify JS edits with `node --check` and run `--selftest` after Native AOT publishes. Strip loose `*.pdb` and `*.dll` from `dist\`.
6. **Shift Left**: Validate, test, and catch defects as early as possible when writing code or adding features:
   - Clarify invariants, edge cases, and failure modes before writing code (especially null/legacy DB rows, missing files, window resizing, and DPI/input scaling).
   - Write or update targeted tests alongside the implementation rather than after the fact, and run fast local checks (`node --check`, static/lint scans, unit tests, schema/data checks) immediately per edit before building or publishing.
   - Verify Native AOT compatibility (trimming/reflection, serialization contexts) and run `--selftest` before promoting from Prototype to Live.
