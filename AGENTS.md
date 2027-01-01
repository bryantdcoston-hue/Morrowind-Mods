# Morrowind Mods — shared development contract

Development target: OpenMW 0.52.0, Morrowind GOTY, Windows 11, MO2, NEMAS 5.2.

Read and follow the [Cod3x Agent Contract](https://github.com/DreamWeave-MP/S3ctors-S3cret-St4sh/blob/main/content/cod3x/AGENTS.md), [Cod3x documentation](https://dreamweave-mp.github.io/S3ctors-S3cret-St4sh/cod3x/docs/), and the active mod's AGENTS.md. Verify claims against the version-specific [OpenMW Lua API](https://openmw.readthedocs.io/en/openmw-0.52.0/reference/lua-scripting/index.html) and [engine source](https://github.com/OpenMW/openmw/tree/openmw-0.52.0).

- Dean is a beginner programmer: explain concepts, why the proposed workflow works, and how to test it.
- Verify primary sources; distinguish evidence, assumptions, preferences and open questions.
- Agree on design and scope before adding behavior; question suboptimal choices constructively.
- Inspect current files, per-mod contracts and Git history before changing them.
- Keep each mod independently installable. Avoid speculative shared runtime frameworks.
- Keep runtime data minimal, use correct script contexts, namespaced IDs, bounded work and explicit lifecycle handling.
- Run the actual Cod3x context probes and project diagnostics, standalone LuaJIT tests, and version-specific integration tests before claiming the corresponding gate passed.
- Document limitations and failures. A mock is not an engine test; untested compatibility is not verified compatibility.
- For integration, first use a disposable vanilla save and then a disposable NEMAS 5.2 save.
- Never commit passwords, access tokens, private config or logs, entire external modlists or game data, or vendored development tool archives and build outputs.
- Preserve commit history, use narrowly scoped changes and meaningful commit messages. Use branches/pull requests when significant changes need review, and tags for reproducible development checkpoints.
- Do not publish public releases or choose a license without discussing it with Dean.
