# Validation — 0.1.1 registration smoke test

Target: OpenMW 0.52.0, Morrowind GOTY, NEMAS 5.2.
Static Cod3x gate: PASS using the documented project-local annotation correction.
Standalone Lua 5.4 and LuaJIT 2.1.1767980792 (matches the reported OpenMW LuaJIT revision), plus 2.1.1795877850 comparison, syntax and mock tests: PASS.
In-game tests: PENDING.
This is not a gameplay release.

## Manual audit

| Area | Finding |
| --- | --- |
| Contexts | Narrow LOAD and PLAYER declarations; registered in the manifest. |
| Ownership | LOAD registers records; PLAYER reads engine-owned effect state. No global script, foreign actor attachment or interface override. |
| Engine contracts | Verified registration, effect/spell fields, ranges, handlers and active-effect magnitude against 0.52.0 API and tagged bindings. |
| Errors | Explicit assertions for invalid registration, including missing first spell effect. No routine pcall. |
| Identity | Namespaced IDs; no vanilla records rewritten. Collision with identical IDs not experimentally ruled out. |
| State | Numeric transient state; onLoad invalidates diagnostic snapshot; no serialized or cross-context state. |
| Repeated work | One bounded effect query per 0.2 simulation seconds; no crosshair scanning/HUD rebuild. Performance not measured. |

## Tool provenance

User-provided Cod3x 1.0 ZIP SHA-256:
`cadea6a08e7b1dc6aacea074482aba49eb6f5e1bb74a5739aae64ea0a12ba4fe`

User-provided Linux x86-64 Lua Language Server 3.19.4 TAR.GZ SHA-256:
`a43117ea088ff99c5b312e57c2d491d5fe4d31c9014550778d95aee1e356a558`

Hashes were calculated locally; no independent publisher checksum comparison.
The original archive and its extracted contents were preserved. LuaLS --version
returned 3.19.4.

## Cod3x annotation correction

Unmodified Cod3x 1.0 produced three missing-fields warnings on the registration
script. These were caused by its annotation of assignment to magicEffects.records
and spells.records as complete engine-returned records, although the engine
accepts partial table drafts. Spell effect drafts require an effect ID, but the
engine assigns their indices and resolves effects itself.

Verified against the 0.52.0 engine's tableToMagicEffect, tableToSpell,
tableToEnamStruct and tableToEffectList implementations:
https://github.com/OpenMW/openmw/blob/openmw-0.52.0/apps/openmw/mwlua/magictypebindings.cpp
The original Cod3x example also uses partial record tables.

The correction, tooling/cod3x-1.0-content-drafts.patch, is a project-local
annotation patch, not an engine or runtime code patch. It distinguishes draft
input types from resolved record types. A narrow cast at the read boundary
describes a known engine-returned MagicEffect record. No diagnostic is disabled.
This is not an upstream Cod3x fix; recheck the patch when upgrading Cod3x.

## Actual diagnostics

LuaLS 3.19.4, warning-level checks, Cod3x context plugin enabled:

| Check | Exit | Result |
| --- | --- | --- |
| Invalid MENU import of openmw.types | 1 | Expected context warning |
| Valid PLAYER import of openmw.types | 0 | No problems |
| Invalid draft (wrong types and missing ID) | 1 | Three expected warnings |
| Valid partial draft | 0 | No problems |
| Both mod runtime scripts | 0 | No problems |

Standalone system Lua 5.4 parsed both scripts, and tests/smoke.lua passed registration,
player polling, activation, expiration, reload and missing-effect checks.
Subsequent LuaJIT 2.1.1795877850 (Linux x64) syntax checks and the same standalone
mock tests passed with JIT enabled and disabled. The Cod3x gate was also rerun
successfully. See docs/TOOLCHAIN.md for pinned source and observed results.
The version-matched LuaJIT 2.1.1767980792 build also passed all syntax/mock tests with JIT enabled and disabled, and Cod3x was rerun successfully. Standalone runtimes are not OpenMW integration tests.

## Reproduce the gate

Requirements: Git, Python 3, extracted unmodified Cod3x 1.0, LuaLS 3.19.4, LuaJIT 2.1 (pinned version in docs/TOOLCHAIN.md).

```
python tooling/validate_cod3x.py --cod3x /path/to/Cod3x --luals /path/to/lua-language-server --output /path/to/new/report-directory
luajit tests/smoke.lua
```

The gate makes a temporary annotation copy, checks/applies the patch, uses the
bundled Cod3x example configuration, runs positive and negative fixtures and then
checks both mod Lua files. Reports are saved outside the repository. See
docs/diagnostic-results.txt for recorded diagnostic summaries. The Windows
.luarc.json example targets C:/Modding/Tools/Cod3x-project, which is a suggested
location for a patched working copy, not a verified directory on Dean's PC.
Standalone tests are not OpenMW-facing scripts and are checked separately.

## Remaining validation

- OpenMW 0.52.0 clean test profile: registration, spell UI, casting, expiration,
  repeat casting and runtime error log. Then repeat against NEMAS 5.2.
- Future spellmaking/enchanting integration and all actor inspection behavior
  are not yet tested or implemented.

No new gameplay features were added by this audit. See README.md for the
limited test procedure and AGENTS.md for the development contract.
