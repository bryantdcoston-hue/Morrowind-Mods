# Identify Magic — 0.1.1 (registration smoke test)

Target: Morrowind GOTY, OpenMW 0.52.0, NEMAS 5.2 / MO2.
This is a development source checkpoint, not a gameplay release.
The Cod3x gate passed with a documented project-local annotation correction.
Use an isolated test save only. See docs/VALIDATION.md, AGENTS.md, and tooling/validate_cod3x.py for the checks.

## Scope

- A unique, self-only Mysticism magic effect registered using the native LOAD context.
- A 30-point, 20-second diagnostic spell with fixed cost 1 and guaranteed casting.
- A PLAYER script observes the actual aggregate magnitude on the player and reports
  activation/expiration, independently of how the player acquired the effect.
- Effect is eligible for spellmaking and enchanting; their in-game functionality
  will be tested separately.
- No actor inspection, HUD, range scaling, resistance, filters, or persistent mod state.

The spell and base cost are deliberately provisional. The effect uses existing
Telekinesis visual/audio metadata, not Telekinesis behavior; neither its record nor
any other vanilla record is modified.

## Install and test

Use a clean OpenMW test installation/profile first when possible, then repeat in
NEMAS. Do not use a valued save. Close the game before installing or changing LOAD scripts.

Install the ZIP into MO2 as a separate mod and enable it. The data root must contain
IdentifyMagic.omwscripts and scripts/identify_magic/ directly. Activate the script
manifest using the same OpenMW integration that enables other Lua mods in NEMAS.
MO2 may represent manifests with a synthetic .esp suffix; the real manifest is
IdentifyMagic.omwscripts. Do not rename the actual file. If the entry does not show
up, stop and report what MO2 displays; don't edit the installation-local config.

Launch OpenMW 0.52.0 through the appropriate profile. Load a disposable save or finish
character creation in a new game. Open the in-game console (~ or the key above Tab)
and enter:

    player->AddSpell "bdc_identify_magic_spell"

Close the console. Find Identify Magic (Test) in the magic menu, equip it, enter
spellcasting stance and cast. It costs 1 magicka.

Expected:
1. The spell is present with the custom Identify Magic effect, 30 points for 20 sec
   on Self.
2. A brief diagnostic message appears: Identify Magic test: Active (magnitude 30.0).
3. The active effect appears in the player's normal magic display.
4. After 20 seconds of unpaused simulation, another message says the effect ended.
5. Recasting repeats the activation/expiration transition.

No actor effect inspection is expected in this milestone.

If the console reports the ID is unknown, the game fails to start, the effect is
missing, or diagnostic messages do not appear, provide the relevant openmw.log
lines (search for Identify Magic, bdc_identify_magic, or Lua errors) and what
you observed. Windows' default log directory is Documents\My Games\OpenMW;
MO2 or a custom config may redirect it. Redact personal file paths if desired.

Expected log lines (prefix may include additional OpenMW context):
    [Identify Magic 0.1.1] Registered effect bdc_identify_magic and spell bdc_identify_magic_spell
    [Identify Magic 0.1.1] Runtime records verified
    [Identify Magic 0.1.1] Inactive (initial state)
    [Identify Magic 0.1.1] Active (magnitude 30.0)
    [Identify Magic 0.1.1] Inactive (effect ended)

Do not remove the mod from a save you intend to retain. Dispose of the test save
or return to the pre-install save if you disable the mod.

## Technical references

- OpenMW 0.52.0 Lua overview: https://openmw.readthedocs.io/en/openmw-0.52.0/reference/lua-scripting/overview.html
- Content API: https://openmw.readthedocs.io/en/openmw-0.52.0/reference/lua-scripting/openmw_content.html
- Core magic API: https://openmw.readthedocs.io/en/openmw-0.52.0/reference/lua-scripting/openmw_core.html
- Actor API: https://openmw.readthedocs.io/en/openmw-0.52.0/reference/lua-scripting/openmw_types.html
- Engine handlers: https://openmw.readthedocs.io/en/openmw-0.52.0/reference/lua-scripting/engine_handlers.html
- Tagged magic record bindings: https://github.com/OpenMW/openmw/blob/openmw-0.52.0/apps/openmw/mwlua/magictypebindings.cpp

## Validation boundary

The source is reviewed against the official version-specific API and tagged engine
bindings. Local Lua syntax/logic tests use mocked engine APIs. Only the actual
OpenMW runtime can establish that engine registration, normal spell UI, casting,
and expiration behave as expected.

## Recover the source repository

The development ZIP includes a complete Git history bundle alongside the source
snapshot. To recover version history, extract the ZIP, then use
`git clone identify-magic.git.bundle identify-magic` in the extraction directory.
The separate installation ZIP contains only the contents of mod/.
