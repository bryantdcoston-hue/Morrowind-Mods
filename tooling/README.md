# Development tooling

External dependencies: Git, Python 3, Cod3x 1.0, Lua Language Server 3.19.4 and LuaJIT 2.1.1767980792 (matches the OpenMW log; previous 2.1.1795877850 retained for comparison). Keep tool installations, upstream OpenMW sources and local data outside this repository. See the [pinned toolchain source and test record](../mods/identify-magic/docs/TOOLCHAIN.md).

Run per-mod checks from the mod development root, for example:

    cd mods/identify-magic
    python tooling/validate_cod3x.py --cod3x /path/to/Cod3x --luals /path/to/lua-language-server --output /path/to/new/report-directory
    luajit tests/smoke.lua

The per-mod validator applies a documented Cod3x annotation correction to a temporary copy and proves the plugin is active. Don't put development tools in an install archive. Share tooling between mods only when it is genuinely needed.

See [Local validation and review worker](local-worker.md) for the optional Windows workflow, approval rules, recovery steps and test history.
