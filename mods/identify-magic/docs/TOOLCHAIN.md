# Local toolchain checkpoint — 2027-01-01

The toolchain is a development dependency, not something packaged in the mod.
No runtime mod code changed in this checkpoint.

## OpenMW source
- User-supplied archive: openmw-openmw-0.52.0.zip
- SHA-256: 94fc54debf43b4131702fe933e589d5488cdccc7268c7e137837816e1ed806dd
- ZIP integrity passed; 4,063 entries; CMake version fields 0.52.0.
- Local extraction: .tools/openmw-source/openmw-openmw-0.52.0 (workspace-relative; outside mod repository).
- Engine version log: apps/openmw/mwlua/luamanagerimp.cpp calls LuaUtil::getLuaVersion() in components/lua/luastate.cpp; request the player's actual Windows "Lua version:" log line.

## LuaJIT
- Official mirror: https://github.com/LuaJIT/LuaJIT
- Branch: v2.1, commit b82d612fe6d4d9901e63cb9fb9d7ddd201b03180
- Commit timestamp: 2026-11-28T14:57:30Z (1795877850)
- Root Git tree: 08b6b9343928584ba1e650c3b56d0187a258ed05
- Verified 232 blobs, each exact byte count and Git SHA-1; source manifest retained.
- GitHub branch metadata was unsigned; hash verification establishes fidelity to the official mirror's reported source, not an independent signature.
- Direct TLS-protected Git fetch attempts in the workspace had failed certificate validation; no certificate bypass was attempted. GitHub connector fetched the source by pinned commit instead.
- For the source snapshot, .relver was expanded to the commit timestamp, matching the upstream .gitattributes export-subst convention. No other source modification was made.
- Built with GCC 14.2.0 and GNU Make 4.4.1, Linux x64:
  make -j4 PREFIX=/absolute/path/to/tools/luajit
  make install PREFIX=/absolute/path/to/tools/luajit
- Verified binary: LuaJIT 2.1.1795877850, Lua 5.1, Linux x64.
- Export the installed bin directory onto PATH, or use its absolute path.
- A private source snapshot and checkpoint are retained separately from the mod source. Do not commit upstream source, tool binaries, or local configs to the mod repository.

## Actual validation
- Initial version probe assumed jit.version_num == 20100, which is incorrect for this rolling branch (20199); corrected the probe to match version string and record the actual numeric value. This was a probe issue, not a source/runtime failure.
- Both runtime scripts parsed under LuaJIT using loadfile.
- tests/smoke.lua passed with JIT enabled and with -joff.
- Tests cover mocked registration, polling, activation, expiration, reload, and missing-effect diagnostics.
- LuaLS 3.19.4 / Cod3x corrected annotations: deliberate errors detected, valid fixtures and project clean.
- Windows engine integration still not performed; standalone tests do not emulate engine bindings or the OpenMW sandbox completely.
- GitHub account connected; no repository exposed at time of test. Local Git history preserved.
