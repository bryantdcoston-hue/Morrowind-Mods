# Identify Magic — Morrowind Mods engineering contract

Target: OpenMW 0.52.0 (Lua API v167), LuaJIT, Morrowind GOTY, Windows 11,
MO2, NEMAS 5.2. Development is staged and collaborative. Explain unfamiliar
concepts to Dean; do not expand agreed scope without approval.

## Authority and evidence
- Apply the Cod3x Agent Contract:
  https://github.com/DreamWeave-MP/S3ctors-S3cret-St4sh/blob/main/content/cod3x/AGENTS.md
- Use the [Cod3x field manual](https://dreamweave-mp.github.io/S3ctors-S3cret-St4sh/cod3x/docs/),
  in particular [LuaLS](https://dreamweave-mp.github.io/S3ctors-S3cret-St4sh/cod3x/docs/tooling/luals/),
  [Source Diving](https://dreamweave-mp.github.io/S3ctors-S3cret-St4sh/cod3x/docs/tooling/source-diving/)
  and [Testing](https://dreamweave-mp.github.io/S3ctors-S3cret-St4sh/cod3x/docs/tooling/testing/).
- Verify against the [0.52.0 API](https://openmw.readthedocs.io/en/openmw-0.52.0/reference/lua-scripting/index.html)
  and [tagged engine source](https://github.com/OpenMW/openmw/tree/openmw-0.52.0).
  Distinguish documented contract, measured evidence, derivation, preference,
  and unresolved questions. Never invent an API, assume a userdata is a Lua
  table, or treat a mock as an engine test.
- Inspect current code and Git history before changing existing behavior.

## Implementation rules
- Every OpenMW-facing Lua file declares its narrow real `---@omw-context`.
  Register scripts via the correct .omwscripts context; never probe permission
  by catching failures. Keep Cod3x and all developer tools out of runtime data.
- Prefer direct, readable behavior; avoid speculative utilities, wrappers,
  global scripts, broad events, or persistent state without a demonstrated need.
- Explicitly own transient state, its invalidation, and UI lifecycle.
  Use stable namespaced IDs; do not silently replace other mods' records.
- Validate boundary values with meaningful errors. Do not blanket-wrap code
  in pcall or suppress genuine diagnostics. Read optional fields as optional.
- Bound recurring work and avoid unnecessary engine calls, allocations and
  UI redraws. Measure before optimizing; never claim unmeasured performance.
- Preserve normal spell mechanics unless a documented design decision changes them.

## Mandatory validation gate
1. Confirm the Cod3x annotation archive and LuaLS version and configure the
   actual local paths in .luarc.json (LuaJIT, context plugin).
2. Prove the context plugin is active: a temporary MENU script requiring
   openmw.types must produce a context diagnostic; changing to PLAYER must
   remove that diagnostic. Then remove the temporary probe.
3. Run `python tooling/validate_cod3x.py --help` for the reproducible Cod3x
   gate using LuaLS and review its evidence. The tool applies the documented
   Cod3x 1.0 draft-record annotation correction to a temporary copy;
   never alter or suppress the original diagnostics.
   Verify ambiguous annotation claims against the tagged engine source.
   No unresolved errors or warnings in mod code before handing off a build.
4. Run standalone tests (`luajit tests/smoke.lua` from repository root).
   If only another Lua runtime is available, record it and do not claim
   LuaJIT compatibility solely on that basis.
5. Review the manifest, IDs, requirements, Git diff and source documentation.
   Package only mod/ contents for a game install; exclude development tooling.
6. Test an isolated disposable save in the actual OpenMW version; then test
   against NEMAS 5.2. Record observations and logs. No claims of compatibility
   until tested, and no removal from a valued save.

Do not mark a gate passed when the tool could not run. If tooling is blocked,
report the blocker and keep the build at development-checkpoint status.
