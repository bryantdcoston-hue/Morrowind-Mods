---@omw-context player

-- Player context: observe the custom effect. No crosshair work in this test.
local core = require('openmw.core')
local self = require('openmw.self')
local types = require('openmw.types')
local ui = require('openmw.ui')

local EFFECT_ID = 'bdc_identify_magic'
local SPELL_ID = 'bdc_identify_magic_spell'
local PREFIX = '[Identify Magic 0.1.1] '
local CHECK_INTERVAL = 0.2 -- Simulation seconds; avoids querying every frame.

local elapsed = 0
local lastMagnitude
local checkedRecords = false

local function verifyRecords()
    local effect = assert(core.magic.effects.records[EFFECT_ID],
        PREFIX .. 'Custom effect is missing at runtime')
    local spell = assert(core.magic.spells.records[SPELL_ID],
        PREFIX .. 'Test spell is missing at runtime')

    assert(effect.school == 'mysticism', PREFIX .. 'Wrong magic school')
    assert(effect.onSelf and not effect.onTouch and not effect.onTarget,
        PREFIX .. 'Wrong casting range flags')
    assert(effect.hasMagnitude and effect.hasDuration,
        PREFIX .. 'Magnitude or duration missing')
    assert(effect.allowsSpellmaking and effect.allowsEnchanting,
        PREFIX .. 'Spellmaking or enchanting flag missing')
    assert(not effect.harmful and effect.unreflectable,
        PREFIX .. 'Wrong harmful or reflection flag')
    local firstEffect = assert(spell.effects[1], PREFIX .. 'Test spell has no effects')
    assert(firstEffect.id == EFFECT_ID,
        PREFIX .. 'Test spell does not reference our effect')

    print(PREFIX .. 'Runtime records verified')
    checkedRecords = true
end

local function onUpdate(dt)
    if dt <= 0 then
        return
    end
    elapsed = elapsed + dt
    if elapsed < CHECK_INTERVAL then
        return
    end
    elapsed = 0

    if not checkedRecords then
        verifyRecords()
    end

    -- The current magnitude comes from the engine, not a timer or cast event.
    local effect = types.Actor.activeEffects(self):getEffect(EFFECT_ID)
    local magnitude = effect.magnitude
    if magnitude == lastMagnitude then
        return
    end

    local wasActive = lastMagnitude ~= nil and lastMagnitude > 0
    local isActive = magnitude > 0
    lastMagnitude = magnitude

    if isActive then
        local message = ('Active (magnitude %.1f)'):format(magnitude)
        print(PREFIX .. message)
        if not wasActive then
            ui.showMessage('Identify Magic test: ' .. message)
        end
    elseif wasActive then
        print(PREFIX .. 'Inactive (effect ended)')
        ui.showMessage('Identify Magic test: effect ended')
    else
        print(PREFIX .. 'Inactive (initial state)')
    end
end

local function onLoad()
    -- Re-read authoritative engine state after loading a save.
    elapsed = 0
    checkedRecords = false
    lastMagnitude = nil
end

return {
    engineHandlers = {
        onUpdate = onUpdate,
        onLoad = onLoad,
    },
}
