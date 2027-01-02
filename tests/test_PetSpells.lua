local lu = require('luaunit')
loadfile('wow_functions.lua')()
loadfile('../scripts/build_utils/wow_api/spell.lua')()
loadfile('../scripts/build_utils/utils/load_toc.lua')('../LibHunterPetInfo.toc', { 'BeastLoreEvents.lua' })

_G['test'] = {}
local test = _G['test']
---@type LibHunterPetSpells
local PetSpells = _G.LibStub('LibHunterPetSpells')

local wow_major = math.floor(tonumber(select(4, _G.GetBuildInfo()) / 10000))

function test.testGetSpellInfo()
    local spell = PetSpells.getSpellInfo(16829)
    lu.assertEquals(spell['rank'], 3)
    lu.assertEquals(spell['icon'], 'ability_druid_rake')
end

function test.testGetSpellRank()
    local spell = PetSpells.getSpellRank(16827, 3)
    lu.assertEquals(spell['rank'], 3)
    lu.assertEquals(spell['icon'], 'ability_druid_rake')
end

function test.testGetSpellRanks()
    local ranks = PetSpells.getSpellRanks('ability_druid_rake')
    lu.assertEquals(ranks[2], 16828)
end

function test.testGetSpellFromIcon()
    local spellId, spellName, iconTexture = PetSpells.getSpellFromIcon('spell_nature_starfall', 2)
    lu.assertEquals(spellId, 24497)
    lu.assertEquals(spellName, 'Arcane Resistance')
    lu.assertEquals(iconTexture, 136096)
end

function test.testGetSpellFromIcon2()
    local spellId = PetSpells.getSpellFromIcon("spell_shadow_burningspirit", 3)
    lu.assertEquals(spellId, 23148)
end

function test.testGetSpellSources()
    local expected
    if os.getenv('GAME_VERSION') == 'classic' then
        expected = { 2563, 4143, 2565, 2727, 4341, 4413, 4396, 4411, 4344, 4412 }
    else
        expected = { 2563, 4143, 2565, 2727, 4341, 4343, 4412, 2753, 4344 }
    end

    local source = PetSpells.getSpellSources(17258)
    lu.assertEquals(source, expected)
end

function test.testGetSpellSourceTrainer()
    local source = PetSpells.getSpellSources(24444)
    lu.assertEquals(source, 'trainer')
end

function test.testGenerateNamesToIcons()
    local iconNames = PetSpells.generateNamesToIcons()
    lu.assertEquals(iconNames['Bite'], 'ability_racial_cannibalize')
end

function test.testIdToName()
    local idNames = PetSpells.idToName()
    lu.assertEquals(idNames['Bite'], 17253)
end

function test.testLearnableByFamily()
    local status = PetSpells.learnableByFamily('ability_druid_rake', 4)
    lu.assertEquals(status, true)
    local status2 = PetSpells.learnableByFamily('ability_druid_rake', 3)
    lu.assertEquals(status2, false)
end

function test.testLearnableByFamilyBaseSpellId()
    local status = PetSpells.learnableByFamily(16827, 4) --Bear learns claw
    lu.assertEquals(status, true)
    local status2 = PetSpells.learnableByFamily(16827, 3) --Spider does not learn claw
    lu.assertEquals(status2, false)
end

function test.testLearnableByFamilyRank2SpellId()
    local status = PetSpells.learnableByFamily(16828, 4) --Bear learns claw
    lu.assertEquals(status, true)
    local status2 = PetSpells.learnableByFamily(16828, 3) --Spider does not learn claw
    lu.assertEquals(status2, false)
end

function test.testLearnableByFamilies()
    --Added in Burning Crusade
    if wow_major >= 2 then
        local families = PetSpells.learnableByFamilies('inv_weapon_shortblade_28')
        lu.assertEquals(families, { 5, 31 })
    end
end

function test.testGetFamilySpells()
    local spells = PetSpells.getFamilySpells(5)
    for _, spell in ipairs(spells) do
        if spell['SpellID'] == 23099 then
            lu.assertEquals(spell['icon'], 'ability_druid_dash')
            return
        end
    end
    error('Spell not found')
end

os.exit(lu.LuaUnit.run())