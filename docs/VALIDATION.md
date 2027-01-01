# Validation status — milestone 1 development checkpoint

This is a source workspace, NOT an MO2 installation archive.
The existing 0.1.0 gameplay smoke test has not passed the Cod3x gate.

## Manual audit

| Area | Finding | Status |
| --- | --- | --- |
| Context declarations | Added narrow LOAD and PLAYER Cod3x annotations. | Fixed |
| Script ownership | LOAD registers records; PLAYER reads engine-owned effect state. No global script, actor attachment or interface override. | Reviewed |
| Engine contracts | 0.52 content record registration, effect and spell fields, ranges, handler registration and active-effect magnitude were checked against official API/tagged bindings. | Reviewed, runtime pending |
| Error handling | Existing explicit assertions report invalid registration; added an assertion for the previously unguarded first spell effect; no routine pcall in runtime code. | Reviewed |
| Identity | New IDs `bdc_identify_magic` and `bdc_identify_magic_spell`; no vanilla record is rewritten. Collision with another script using identical IDs is not experimentally verified. | Reviewed, collision test pending |
| State and lifetime | The player holds numeric state only; onLoad invalidates its diagnostic snapshot; no serialized or cross-context state. | Reviewed |
| Repeated work | One bounded effect query every 0.2 simulation seconds, no crosshair scanning or HUD rebuild; messages on state transitions. Cost unmeasured. | Reviewed |
| Tooling | Persistent project contract and example LuaLS config now included. | Config prepared |
| Actual Cod3x context diagnostics | Cod3x archive not installed; LuaLS executable not available. GitHub clone failed certificate verification. No TLS bypass attempted. | BLOCKED |
| Local syntax and mock regression testing | Both mod scripts parsed with system Lua 5.4. Mock registration, activation, expiration, reload, and missing-effect diagnostic passed. This is not LuaJIT or Cod3x. | PASS (local only) |
| OpenMW integration | OpenMW unavailable in this environment. | BLOCKED |

The prior mock test is not proof of OpenMW binding semantics. The code uses the
official contract for getEffect: when the effect is absent or expires, its
magnitude is 0. If Cod3x disagrees, inspect the annotation and engine source.

## What the configuration does

The supplied .luarc.json is configured for the suggested Windows directory
`C:/Modding/Tools/Cod3x`. That is a chosen example location, not an observed
folder on Dean's PC. Change the two absolute paths to the real directory
containing `openmw/` and `omw_context_plugin.lua`.

Tests are standalone Lua code, not OpenMW-facing scripts, and are excluded
from the OpenMW LuaLS diagnostic workspace; run them separately. No
diagnostic severity or code is disabled for mod source.

## Prove Cod3x is active

Use the Cod3x guide:
https://dreamweave-mp.github.io/S3ctors-S3cret-St4sh/cod3x/docs/zero-to-hero/setup-cod3x/

1. Create a temporary file at the workspace root (not inside mod/).
2. Temporarily declare `---@omw-context menu` and require `openmw.types`.
   The context plugin should diagnose this invalid import.
3. Change the annotation to `player`. The context diagnostic should disappear.
   An unrelated unused-variable diagnostic does not mean the probe failed.
4. Remove the temporary file. Record the LuaLS version and Cod3x archive
   version/checksum. Run the full workspace diagnostics with the active plugin.

LuaLS standalone diagnosis report:
https://luals.github.io/wiki/diagnosis-report/

For a correctly configured local workspace, the command is
`lua-language-server --check <workspace-path> --checklevel=Warning`.
Where using a platform-specific config, pass `--configpath=<config-path>`.
Review the resulting check.json and verify that the runtime plugin loaded.
A clean report without a demonstrated positive/negative context probe is
insufficient evidence.

## Agreed scope

No gameplay features were added by this audit. The future design remains
self-only Mysticism, crosshair targeting, magnitude as perception range,
all active-effect information initially, resistance as reduced perception
range, and later independent display/category settings. Spellmaking and
enchanting are intended, but remain untested.
