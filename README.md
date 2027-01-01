# Morrowind Mods

Original Lua mods for OpenMW 0.52.0 / Morrowind GOTY, developed collaboratively for a Windows 11, MO2, NEMAS 5.2 setup. The project is independently installable mods, not a runtime framework.

## Mods

| Mod | Stage | Navigation |
| --- | --- | --- |
| Identify Magic | 0.1.1 registration smoke test; in-game test pending | [Mod source and test guide](mods/identify-magic/README.md) |
| Inspect Container | Planned | [Design notes](docs/design/roadmap.md) |
| Settle | Planned | [Design notes](docs/design/roadmap.md) |

## Start here

- [Development contract](AGENTS.md)
- [Design decisions and roadmap](docs/design/roadmap.md)
- [Technical reference index](docs/research/README.md)
- [Compatibility and integration testing](docs/compatibility/README.md)
- [Toolchain setup and logs](tooling/README.md)
- [Identify Magic validation status](mods/identify-magic/docs/VALIDATION.md)

Each mod has its own runtime package, sources, validation and test documentation. No common runtime dependency is required. Do not install the entire development repository as a mod.

This repository is private while under development. A release license has not been selected yet; discuss licensing before publishing.
