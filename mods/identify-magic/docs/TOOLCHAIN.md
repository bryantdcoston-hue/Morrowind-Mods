# Local toolchain checkpoint — 2027-01-01

The toolchain is a development dependency, not something packaged in the mod.
No runtime mod code changed in this checkpoint.

## OpenMW source
- User-supplied archive: openmw-openmw-0.52.0.zip
- SHA-256: 94fc54debf43b4131702fe933e589d5488cdccc7268c7e137837816e1ed806dd
- ZIP integrity passed; 4,063 entries; CMake version fields 0.52.0.
- Local extraction: .tools/openmw-source/openmw-openmw-0.52.0 (workspace-relative; outside mod repository).
- Engine version log: apps/openmw/mwlua/luamanagerimp.cpp calls LuaUtil::getLuaVersion() in components/lua/luastate.cpp. Dean supplied: `Lua version: Lua 5.1.4 (LuaJIT 2.1.1767980792)`.

## LuaJIT — original comparison build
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
- At the original test, GitHub was connected but the repository was not yet exposed. The subsequently imported private repository was verified to contain all five existing commits and all three original tags.

## Version-matched primary LuaJIT runtime

Dean's OpenMW 0.52.0 Windows log reports LuaJIT 2.1.1767980792. The rolling LuaJIT
release number is the upstream commit timestamp; the official mirror's matching
commit is [707c12bf00dafdfd3899b1a6c36435dbbf6c7022](https://github.com/LuaJIT/LuaJIT/commit/707c12bf00dafdfd3899b1a6c36435dbbf6c7022),
committed 2026-01-09T17:46:32Z. Git root tree:
`0b1d335e5c4700fd8b5a4955d3365c8cdf4bc646`.

- Reused 151 identical Git blobs from the newer official source snapshot, retrieved the remaining 81 via the GitHub connector, verified all 232 byte lengths and Git SHA-1 hashes.
- Expanded .relver to 1767980792 per upstream export-subst. Built/installed with GCC and GNU Make under .tools/luajit-2.1.1767980792, separate from the comparison build. No root access, certificate bypass, or game modifications.
- Actual version: LuaJIT 2.1.1767980792, Lua 5.1, Linux x64.
- Both runtime scripts parsed with loadfile. The unchanged smoke tests passed with JIT enabled and `-joff`. Cod3x/LuaLS rerun: negative controls detected, positive controls and project clean.
- Use this version as the **primary standalone test runtime**; the earlier 2.1.1795877850 remains available for comparison.
- Matching the reported revision does not establish that the Linux build is bit-identical to the Windows engine (build flags, platform and sandbox/integration differ). Actual vanilla and NEMAS in-game testing is still required.
