---@omw-context load

-- Load context: define game records before the main menu.
local content = require('openmw.content')

local EFFECT_ID = 'bdc_identify_magic'
local SPELL_ID = 'bdc_identify_magic_spell'
local PREFIX = '[Identify Magic 0.1.1] '

local function registerRecords()
    -- Inherit only the installed Telekinesis effect's visual/audio metadata and
    -- other defaults. A new ID keeps our effect distinct from Telekinesis.
    local template = assert(content.magicEffects.records['telekinesis'],
        PREFIX .. 'Missing Telekinesis template')
    -- The mutable collection reads back a record, never a draft table.
    ---@cast template openmw.core.MagicEffect

    content.magicEffects.records[EFFECT_ID] = {
        template = template,
        name = 'Identify Magic',
        description = 'Augments the caster\'s sight to perceive active magic.',
        school = 'mysticism',
        baseCost = 1.0, -- Provisional, not balanced.
        onSelf = true,
        onTouch = false,
        onTarget = false,
        hasMagnitude = true,
        hasDuration = true,
        hasAttribute = false,
        hasSkill = false,
        harmful = false,
        unreflectable = true,
        isAppliedOnce = true,
        nonRecastable = false,
        casterLinked = false,
        continuousVfx = false,
        allowsSpellmaking = true,
        allowsEnchanting = true,
    }

    -- Diagnostic spell: fixed magnitude and duration isolate the engine's
    -- registration and active-effect behavior from casting chance and balance.
    content.spells.records[SPELL_ID] = {
        name = 'Identify Magic (Test)',
        type = content.spells.TYPE.Spell,
        cost = 1,
        alwaysSucceedFlag = true,
        starterSpellFlag = false,
        isAutocalc = false,
        effects = {
            {
                id = EFFECT_ID,
                range = content.RANGE.Self,
                area = 0,
                magnitudeMin = 30,
                magnitudeMax = 30,
                duration = 20,
            },
        },
    }

    print(PREFIX .. 'Registered effect ' .. EFFECT_ID .. ' and spell ' .. SPELL_ID)
end

return {
    engineHandlers = {
        onContentFilesLoaded = registerRecords,
    },
}
