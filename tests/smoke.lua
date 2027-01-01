-- Standalone Lua mock test. Run from the repository root with Lua.
-- This cannot prove that OpenMW's C++ bindings work in the real game.
local logs, messages = {}, {}
local oldPrint = print
print = function(message) logs[#logs+1] = message end

local telekinesis = { name = 'Telekinesis' }
local effects = { telekinesis = telekinesis }
local spells = {}
local content = {
    magicEffects = { records = effects },
    spells = { records = spells, TYPE = { Spell = 0 } },
    RANGE = { Self = 0 },
}
package.preload['openmw.content'] = function() return content end

local loadScript = dofile('mod/scripts/identify_magic/load.lua')
loadScript.engineHandlers.onContentFilesLoaded()

local effect = assert(effects.bdc_identify_magic)
local spell = assert(spells.bdc_identify_magic_spell)
assert(telekinesis.name == 'Telekinesis' and effect.template == telekinesis)
assert(effect.school == 'mysticism' and effect.onSelf)
assert(not effect.onTouch and not effect.onTarget)
assert(effect.hasMagnitude and effect.hasDuration)
assert(effect.allowsSpellmaking and effect.allowsEnchanting)
assert(effect.unreflectable and not effect.harmful)
assert(spell.effects[1].id == 'bdc_identify_magic')
assert(spell.effects[1].duration == 20)
assert(spell.effects[1].magnitudeMin == 30 and spell.effects[1].magnitudeMax == 30)
assert(spell.effects[1].range == content.RANGE.Self)
assert(spell.cost == 1 and spell.alwaysSucceedFlag)

local magnitude, reads = 0, 0
local player = {}
package.preload['openmw.core'] = function()
    return { magic = { effects = { records = effects }, spells = { records = spells } } }
end
package.preload['openmw.self'] = function() return player end
package.preload['openmw.types'] = function()
    return { Actor = { activeEffects = function(actor)
        assert(actor == player)
        return { getEffect = function(_, id)
            assert(id == 'bdc_identify_magic')
            reads = reads + 1
            return { magnitude = magnitude }
        end }
    end } }
end
package.preload['openmw.ui'] = function()
    return { showMessage = function(message) messages[#messages+1] = message end }
end
local handlers = dofile('mod/scripts/identify_magic/player.lua').engineHandlers
handlers.onUpdate(0)
handlers.onUpdate(0.1)
assert(reads == 0)
handlers.onUpdate(0.1)
assert(reads == 1 and #messages == 0)
assert(logs[#logs]:match('Inactive %(initial state%)'))

magnitude = 30
handlers.onUpdate(0.2)
assert(#messages == 1 and messages[1]:match('30%.0'))
handlers.onUpdate(0.2)
assert(#messages == 1)
magnitude = 0
handlers.onUpdate(0.2)
assert(#messages == 2 and messages[2]:match('ended'))
handlers.onUpdate(0.2)
assert(#messages == 2)

magnitude = 30
handlers.onLoad()
handlers.onUpdate(0.2)
assert(#messages == 3 and messages[3]:match('30%.0'))
-- Missing spell effects must produce the intended diagnostic, not an
-- incidental attempt to index nil. Protected calls belong in this test only.
local originalEffects = spell.effects
spell.effects = {}
handlers.onLoad()
local ok, err = pcall(handlers.onUpdate, 0.2)
assert(not ok and tostring(err):match('Test spell has no effects'))
spell.effects = originalEffects
print = oldPrint
print('PASS: registration fields, player polling, activation, expiration, reload, missing effect diagnostic')
